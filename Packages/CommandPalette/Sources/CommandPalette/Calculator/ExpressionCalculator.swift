// CommandPalette/Calculator/ExpressionCalculator.swift
// Real-time expression parser and calculator for the Command Palette.
// Supports: arithmetic, parentheses, percentages, powers, basic functions.
// All evaluation is synchronous — it needs to return in < 1ms.

import Foundation

// MARK: - CalculatorResult

public struct CalculatorResult: Sendable {
    public let expression: String
    public let result: Double
    public let formattedResult: String

    public init(expression: String, result: Double) {
        self.expression = expression
        self.result = result
        // Format result: hide trailing .0 for integers
        if result.truncatingRemainder(dividingBy: 1) == 0 && !result.isInfinite {
            self.formattedResult = String(Int64(result))
        } else {
            // Up to 10 significant digits
            let formatter = NumberFormatter()
            formatter.numberStyle = .decimal
            formatter.maximumSignificantDigits = 10
            formatter.usesSignificantDigits = true
            self.formattedResult = formatter.string(from: NSNumber(value: result)) ?? String(result)
        }
    }
}

// MARK: - ExpressionCalculator

/// Parses and evaluates mathematical expressions using a recursive descent parser.
/// Supports: +, -, *, /, ^, %, parentheses, and sqrt/sin/cos/tan/log/ln functions.
public struct ExpressionCalculator: Sendable {

    // MARK: - Public API

    /// Evaluates an expression string.
    /// - Returns: A `CalculatorResult` if the expression is valid, nil otherwise.
    public static func evaluate(_ input: String) -> CalculatorResult? {
        let normalized = normalize(input)
        guard !normalized.isEmpty else { return nil }

        var parser = Parser(expression: normalized)
        guard let result = try? parser.parse(), result.isFinite else { return nil }
        return CalculatorResult(expression: input, result: result)
    }

    /// Returns true if the string looks like a math expression.
    /// Used to decide whether to show the calculator result in the palette.
    public static func looksLikeMathExpression(_ input: String) -> Bool {
        let trimmed = input.trimmingCharacters(in: .whitespaces)
        // Must contain at least one digit and at least one operator/function
        let hasDigit = trimmed.rangeOfCharacter(from: .decimalDigits) != nil
        let hasOperator = trimmed.rangeOfCharacter(from: CharacterSet(charactersIn: "+-*/^%()")) != nil
        let hasFunction = ["sqrt", "sin", "cos", "tan", "log", "ln", "abs", "floor", "ceil"].contains { trimmed.lowercased().hasPrefix($0) }
        return hasDigit && (hasOperator || hasFunction)
    }

    // MARK: - Private Normalization

    private static func normalize(_ input: String) -> String {
        let s = input
            .trimmingCharacters(in: .whitespaces)
            .replacingOccurrences(of: "×", with: "*")
            .replacingOccurrences(of: "÷", with: "/")
            .replacingOccurrences(of: "**", with: "^")
        return s
    }
}

// MARK: - Recursive Descent Parser

private struct Parser {
    let expression: String
    var index: String.Index

    init(expression: String) {
        self.expression = expression
        self.index = expression.startIndex
    }

    mutating func parse() throws -> Double {
        let result = try parseExpression()
        skipWhitespace()
        guard index == expression.endIndex else {
            throw CalcError.unexpectedCharacter
        }
        return result
    }

    // expression = term (('+' | '-') term)*
    mutating func parseExpression() throws -> Double {
        var left = try parseTerm()
        skipWhitespace()

        while index < expression.endIndex {
            let char = expression[index]
            if char == "+" {
                index = expression.index(after: index)
                left += try parseTerm()
            } else if char == "-" {
                index = expression.index(after: index)
                left -= try parseTerm()
            } else {
                break
            }
            skipWhitespace()
        }
        return left
    }

    // term = power (('*' | '/' | '%') power)*
    mutating func parseTerm() throws -> Double {
        var left = try parsePower()
        skipWhitespace()

        while index < expression.endIndex {
            let char = expression[index]
            if char == "*" {
                index = expression.index(after: index)
                left *= try parsePower()
            } else if char == "/" {
                index = expression.index(after: index)
                let right = try parsePower()
                guard right != 0 else { throw CalcError.divisionByZero }
                left /= right
            } else if char == "%" {
                index = expression.index(after: index)
                left = left / 100.0
            } else {
                break
            }
            skipWhitespace()
        }
        return left
    }

    // power = unary ('^' unary)*
    mutating func parsePower() throws -> Double {
        let base = try parseUnary()
        skipWhitespace()

        if index < expression.endIndex && expression[index] == "^" {
            index = expression.index(after: index)
            let exponent = try parseUnary()
            return pow(base, exponent)
        }
        return base
    }

    // unary = '-' unary | primary
    mutating func parseUnary() throws -> Double {
        skipWhitespace()
        if index < expression.endIndex && expression[index] == "-" {
            index = expression.index(after: index)
            return -(try parseUnary())
        }
        if index < expression.endIndex && expression[index] == "+" {
            index = expression.index(after: index)
            return try parseUnary()
        }
        return try parsePrimary()
    }

    // primary = number | '(' expression ')' | function '(' expression ')'
    mutating func parsePrimary() throws -> Double {
        skipWhitespace()
        guard index < expression.endIndex else { throw CalcError.unexpectedEnd }

        // Parenthesized expression
        if expression[index] == "(" {
            index = expression.index(after: index)
            let result = try parseExpression()
            skipWhitespace()
            guard index < expression.endIndex && expression[index] == ")" else {
                throw CalcError.missingClosingParen
            }
            index = expression.index(after: index)
            return result
        }

        // Function call
        if expression[index].isLetter {
            return try parseFunction()
        }

        // Number (including decimal)
        return try parseNumber()
    }

    mutating func parseFunction() throws -> Double {
        var name = ""
        while index < expression.endIndex && (expression[index].isLetter || expression[index] == "_") {
            name.append(expression[index])
            index = expression.index(after: index)
        }

        skipWhitespace()
        guard index < expression.endIndex && expression[index] == "(" else {
            throw CalcError.expectedOpenParen(function: name)
        }
        index = expression.index(after: index)
        let arg = try parseExpression()
        skipWhitespace()
        guard index < expression.endIndex && expression[index] == ")" else {
            throw CalcError.missingClosingParen
        }
        index = expression.index(after: index)

        switch name.lowercased() {
        case "sqrt": return sqrt(arg)
        case "sin": return sin(arg * Double.pi / 180)
        case "cos": return cos(arg * Double.pi / 180)
        case "tan": return tan(arg * Double.pi / 180)
        case "log": return log10(arg)
        case "ln": return log(arg)
        case "abs": return abs(arg)
        case "floor": return floor(arg)
        case "ceil": return ceil(arg)
        case "round": return round(arg)
        default: throw CalcError.unknownFunction(name)
        }
    }

    mutating func parseNumber() throws -> Double {
        skipWhitespace()
        var numStr = ""

        while index < expression.endIndex && (expression[index].isNumber || expression[index] == "." || expression[index] == "e" || expression[index] == "E") {
            numStr.append(expression[index])
            index = expression.index(after: index)
        }

        guard !numStr.isEmpty, let value = Double(numStr) else {
            throw CalcError.invalidNumber(numStr)
        }
        return value
    }

    mutating func skipWhitespace() {
        while index < expression.endIndex && expression[index].isWhitespace {
            index = expression.index(after: index)
        }
    }
}

// MARK: - CalcError

private enum CalcError: Error {
    case unexpectedCharacter
    case unexpectedEnd
    case missingClosingParen
    case divisionByZero
    case expectedOpenParen(function: String)
    case unknownFunction(String)
    case invalidNumber(String)
}
