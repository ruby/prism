# typed: true

# The Prism Ruby parser.
#
# "Parsing Ruby is suddenly manageable!"
#   - You, hopefully
module Prism
  # Raised when requested to parse as the currently running Ruby version but Prism has no support for it.
  class CurrentVersionError < ArgumentError
    # Initialize a new exception for the given ruby version string.
    sig { params(version: String).void }
    def initialize(version); end
  end

  # Returns a parse result whose value is an array of tokens that closely
  # resembles the return value of Ripper.lex.
  #
  # For supported options, see Prism.parse.
  sig { params(source: String, options: ::T.untyped).returns(LexCompat::Result) }
  def self.lex_compat(source, **options); end

  # Load the serialized AST using the source as a reference into a tree.
  sig { params(source: String, serialized: String, freeze: ::T::Boolean).returns(ParseResult) }
  def self.load(source, serialized, freeze = T.unsafe(nil)); end

  # Given a Method, UnboundMethod, Proc, or Thread::Backtrace::Location,
  # returns the Prism node representing it. On CRuby, this uses node IDs when
  # the VM and gem have matching AST versions. Otherwise it uses the source
  # range when available and returns nil if it cannot locate the node.
  # Other implementations can also match by source line number.
  sig { params(callable: ::T.any(Method, UnboundMethod, Proc, Thread::Backtrace::Location)).returns(::T.nilable(Node)) }
  def self.find(callable); end

  VERSION = T.let(nil, String)
  AST_VERSION = T.let(nil, Integer)
  BACKEND = T.let(nil, Symbol)

  sig { params(source: String, filepath: String, attach_comments: ::T::Boolean, command_line: String, encoding: ::T.any(Encoding, FalseClass), freeze: ::T::Boolean, frozen_string_literal: ::T::Boolean, line: Integer, main_script: ::T::Boolean, partial_script: ::T::Boolean, raise_error: ::T.any(Symbol, TrueClass), scopes: T::Array[T::Array[Symbol]], version: String).returns(ParseResult) }
  def self.parse(source, filepath: T.unsafe(nil), attach_comments: T.unsafe(nil), command_line: T.unsafe(nil), encoding: T.unsafe(nil), freeze: T.unsafe(nil), frozen_string_literal: T.unsafe(nil), line: T.unsafe(nil), main_script: T.unsafe(nil), partial_script: T.unsafe(nil), raise_error: T.unsafe(nil), scopes: T.unsafe(nil), version: T.unsafe(nil)); end

  sig { params(source: String, filepath: String, attach_comments: ::T::Boolean, command_line: String, encoding: ::T.any(Encoding, FalseClass), freeze: ::T::Boolean, frozen_string_literal: ::T::Boolean, line: Integer, main_script: ::T::Boolean, partial_script: ::T::Boolean, raise_error: ::T.any(Symbol, TrueClass), scopes: T::Array[T::Array[Symbol]], version: String).void }
  def self.profile(source, filepath: T.unsafe(nil), attach_comments: T.unsafe(nil), command_line: T.unsafe(nil), encoding: T.unsafe(nil), freeze: T.unsafe(nil), frozen_string_literal: T.unsafe(nil), line: T.unsafe(nil), main_script: T.unsafe(nil), partial_script: T.unsafe(nil), raise_error: T.unsafe(nil), scopes: T.unsafe(nil), version: T.unsafe(nil)); end

  sig { params(source: String, filepath: String, attach_comments: ::T::Boolean, command_line: String, encoding: ::T.any(Encoding, FalseClass), freeze: ::T::Boolean, frozen_string_literal: ::T::Boolean, line: Integer, main_script: ::T::Boolean, partial_script: ::T::Boolean, raise_error: ::T.any(Symbol, TrueClass), scopes: T::Array[T::Array[Symbol]], version: String).returns(LexResult) }
  def self.lex(source, filepath: T.unsafe(nil), attach_comments: T.unsafe(nil), command_line: T.unsafe(nil), encoding: T.unsafe(nil), freeze: T.unsafe(nil), frozen_string_literal: T.unsafe(nil), line: T.unsafe(nil), main_script: T.unsafe(nil), partial_script: T.unsafe(nil), raise_error: T.unsafe(nil), scopes: T.unsafe(nil), version: T.unsafe(nil)); end

  sig { params(source: String, filepath: String, attach_comments: ::T::Boolean, command_line: String, encoding: ::T.any(Encoding, FalseClass), freeze: ::T::Boolean, frozen_string_literal: ::T::Boolean, line: Integer, main_script: ::T::Boolean, partial_script: ::T::Boolean, raise_error: ::T.any(Symbol, TrueClass), scopes: T::Array[T::Array[Symbol]], version: String).returns(ParseLexResult) }
  def self.parse_lex(source, filepath: T.unsafe(nil), attach_comments: T.unsafe(nil), command_line: T.unsafe(nil), encoding: T.unsafe(nil), freeze: T.unsafe(nil), frozen_string_literal: T.unsafe(nil), line: T.unsafe(nil), main_script: T.unsafe(nil), partial_script: T.unsafe(nil), raise_error: T.unsafe(nil), scopes: T.unsafe(nil), version: T.unsafe(nil)); end

  sig { params(source: String, filepath: String, attach_comments: ::T::Boolean, command_line: String, encoding: ::T.any(Encoding, FalseClass), freeze: ::T::Boolean, frozen_string_literal: ::T::Boolean, line: Integer, main_script: ::T::Boolean, partial_script: ::T::Boolean, raise_error: ::T.any(Symbol, TrueClass), scopes: T::Array[T::Array[Symbol]], version: String).returns(String) }
  def self.dump(source, filepath: T.unsafe(nil), attach_comments: T.unsafe(nil), command_line: T.unsafe(nil), encoding: T.unsafe(nil), freeze: T.unsafe(nil), frozen_string_literal: T.unsafe(nil), line: T.unsafe(nil), main_script: T.unsafe(nil), partial_script: T.unsafe(nil), raise_error: T.unsafe(nil), scopes: T.unsafe(nil), version: T.unsafe(nil)); end

  sig { params(source: String, filepath: String, attach_comments: ::T::Boolean, command_line: String, encoding: ::T.any(Encoding, FalseClass), freeze: ::T::Boolean, frozen_string_literal: ::T::Boolean, line: Integer, main_script: ::T::Boolean, partial_script: ::T::Boolean, raise_error: ::T.any(Symbol, TrueClass), scopes: T::Array[T::Array[Symbol]], version: String).returns(T::Array[Comment]) }
  def self.parse_comments(source, filepath: T.unsafe(nil), attach_comments: T.unsafe(nil), command_line: T.unsafe(nil), encoding: T.unsafe(nil), freeze: T.unsafe(nil), frozen_string_literal: T.unsafe(nil), line: T.unsafe(nil), main_script: T.unsafe(nil), partial_script: T.unsafe(nil), raise_error: T.unsafe(nil), scopes: T.unsafe(nil), version: T.unsafe(nil)); end

  sig { params(source: String, filepath: String, attach_comments: ::T::Boolean, command_line: String, encoding: ::T.any(Encoding, FalseClass), freeze: ::T::Boolean, frozen_string_literal: ::T::Boolean, line: Integer, main_script: ::T::Boolean, partial_script: ::T::Boolean, raise_error: ::T.any(Symbol, TrueClass), scopes: T::Array[T::Array[Symbol]], version: String).returns(::T::Boolean) }
  def self.parse_success?(source, filepath: T.unsafe(nil), attach_comments: T.unsafe(nil), command_line: T.unsafe(nil), encoding: T.unsafe(nil), freeze: T.unsafe(nil), frozen_string_literal: T.unsafe(nil), line: T.unsafe(nil), main_script: T.unsafe(nil), partial_script: T.unsafe(nil), raise_error: T.unsafe(nil), scopes: T.unsafe(nil), version: T.unsafe(nil)); end

  sig { params(source: String, filepath: String, attach_comments: ::T::Boolean, command_line: String, encoding: ::T.any(Encoding, FalseClass), freeze: ::T::Boolean, frozen_string_literal: ::T::Boolean, line: Integer, main_script: ::T::Boolean, partial_script: ::T::Boolean, raise_error: ::T.any(Symbol, TrueClass), scopes: T::Array[T::Array[Symbol]], version: String).returns(::T::Boolean) }
  def self.parse_failure?(source, filepath: T.unsafe(nil), attach_comments: T.unsafe(nil), command_line: T.unsafe(nil), encoding: T.unsafe(nil), freeze: T.unsafe(nil), frozen_string_literal: T.unsafe(nil), line: T.unsafe(nil), main_script: T.unsafe(nil), partial_script: T.unsafe(nil), raise_error: T.unsafe(nil), scopes: T.unsafe(nil), version: T.unsafe(nil)); end

  sig { params(stream: ::T.untyped, filepath: String, attach_comments: ::T::Boolean, command_line: String, encoding: ::T.any(Encoding, FalseClass), freeze: ::T::Boolean, frozen_string_literal: ::T::Boolean, line: Integer, main_script: ::T::Boolean, partial_script: ::T::Boolean, raise_error: ::T.any(Symbol, TrueClass), scopes: T::Array[T::Array[Symbol]], version: String).returns(ParseResult) }
  def self.parse_stream(stream, filepath: T.unsafe(nil), attach_comments: T.unsafe(nil), command_line: T.unsafe(nil), encoding: T.unsafe(nil), freeze: T.unsafe(nil), frozen_string_literal: T.unsafe(nil), line: T.unsafe(nil), main_script: T.unsafe(nil), partial_script: T.unsafe(nil), raise_error: T.unsafe(nil), scopes: T.unsafe(nil), version: T.unsafe(nil)); end

  sig { params(filepath: ::T.any(String, Pathname, IO), attach_comments: ::T::Boolean, command_line: String, encoding: ::T.any(Encoding, FalseClass), freeze: ::T::Boolean, frozen_string_literal: ::T::Boolean, line: Integer, main_script: ::T::Boolean, partial_script: ::T::Boolean, raise_error: ::T.any(Symbol, TrueClass), scopes: T::Array[T::Array[Symbol]], version: String).returns(ParseResult) }
  def self.parse_file(filepath, attach_comments: T.unsafe(nil), command_line: T.unsafe(nil), encoding: T.unsafe(nil), freeze: T.unsafe(nil), frozen_string_literal: T.unsafe(nil), line: T.unsafe(nil), main_script: T.unsafe(nil), partial_script: T.unsafe(nil), raise_error: T.unsafe(nil), scopes: T.unsafe(nil), version: T.unsafe(nil)); end

  sig { params(filepath: ::T.any(String, Pathname, IO), attach_comments: ::T::Boolean, command_line: String, encoding: ::T.any(Encoding, FalseClass), freeze: ::T::Boolean, frozen_string_literal: ::T::Boolean, line: Integer, main_script: ::T::Boolean, partial_script: ::T::Boolean, raise_error: ::T.any(Symbol, TrueClass), scopes: T::Array[T::Array[Symbol]], version: String).void }
  def self.profile_file(filepath, attach_comments: T.unsafe(nil), command_line: T.unsafe(nil), encoding: T.unsafe(nil), freeze: T.unsafe(nil), frozen_string_literal: T.unsafe(nil), line: T.unsafe(nil), main_script: T.unsafe(nil), partial_script: T.unsafe(nil), raise_error: T.unsafe(nil), scopes: T.unsafe(nil), version: T.unsafe(nil)); end

  sig { params(filepath: ::T.any(String, Pathname, IO), attach_comments: ::T::Boolean, command_line: String, encoding: ::T.any(Encoding, FalseClass), freeze: ::T::Boolean, frozen_string_literal: ::T::Boolean, line: Integer, main_script: ::T::Boolean, partial_script: ::T::Boolean, raise_error: ::T.any(Symbol, TrueClass), scopes: T::Array[T::Array[Symbol]], version: String).returns(LexResult) }
  def self.lex_file(filepath, attach_comments: T.unsafe(nil), command_line: T.unsafe(nil), encoding: T.unsafe(nil), freeze: T.unsafe(nil), frozen_string_literal: T.unsafe(nil), line: T.unsafe(nil), main_script: T.unsafe(nil), partial_script: T.unsafe(nil), raise_error: T.unsafe(nil), scopes: T.unsafe(nil), version: T.unsafe(nil)); end

  sig { params(filepath: ::T.any(String, Pathname, IO), attach_comments: ::T::Boolean, command_line: String, encoding: ::T.any(Encoding, FalseClass), freeze: ::T::Boolean, frozen_string_literal: ::T::Boolean, line: Integer, main_script: ::T::Boolean, partial_script: ::T::Boolean, raise_error: ::T.any(Symbol, TrueClass), scopes: T::Array[T::Array[Symbol]], version: String).returns(ParseLexResult) }
  def self.parse_lex_file(filepath, attach_comments: T.unsafe(nil), command_line: T.unsafe(nil), encoding: T.unsafe(nil), freeze: T.unsafe(nil), frozen_string_literal: T.unsafe(nil), line: T.unsafe(nil), main_script: T.unsafe(nil), partial_script: T.unsafe(nil), raise_error: T.unsafe(nil), scopes: T.unsafe(nil), version: T.unsafe(nil)); end

  sig { params(filepath: ::T.any(String, Pathname, IO), attach_comments: ::T::Boolean, command_line: String, encoding: ::T.any(Encoding, FalseClass), freeze: ::T::Boolean, frozen_string_literal: ::T::Boolean, line: Integer, main_script: ::T::Boolean, partial_script: ::T::Boolean, raise_error: ::T.any(Symbol, TrueClass), scopes: T::Array[T::Array[Symbol]], version: String).returns(String) }
  def self.dump_file(filepath, attach_comments: T.unsafe(nil), command_line: T.unsafe(nil), encoding: T.unsafe(nil), freeze: T.unsafe(nil), frozen_string_literal: T.unsafe(nil), line: T.unsafe(nil), main_script: T.unsafe(nil), partial_script: T.unsafe(nil), raise_error: T.unsafe(nil), scopes: T.unsafe(nil), version: T.unsafe(nil)); end

  sig { params(filepath: ::T.any(String, Pathname, IO), attach_comments: ::T::Boolean, command_line: String, encoding: ::T.any(Encoding, FalseClass), freeze: ::T::Boolean, frozen_string_literal: ::T::Boolean, line: Integer, main_script: ::T::Boolean, partial_script: ::T::Boolean, raise_error: ::T.any(Symbol, TrueClass), scopes: T::Array[T::Array[Symbol]], version: String).returns(T::Array[Comment]) }
  def self.parse_file_comments(filepath, attach_comments: T.unsafe(nil), command_line: T.unsafe(nil), encoding: T.unsafe(nil), freeze: T.unsafe(nil), frozen_string_literal: T.unsafe(nil), line: T.unsafe(nil), main_script: T.unsafe(nil), partial_script: T.unsafe(nil), raise_error: T.unsafe(nil), scopes: T.unsafe(nil), version: T.unsafe(nil)); end

  sig { params(filepath: ::T.any(String, Pathname, IO), attach_comments: ::T::Boolean, command_line: String, encoding: ::T.any(Encoding, FalseClass), freeze: ::T::Boolean, frozen_string_literal: ::T::Boolean, line: Integer, main_script: ::T::Boolean, partial_script: ::T::Boolean, raise_error: ::T.any(Symbol, TrueClass), scopes: T::Array[T::Array[Symbol]], version: String).returns(::T::Boolean) }
  def self.parse_file_success?(filepath, attach_comments: T.unsafe(nil), command_line: T.unsafe(nil), encoding: T.unsafe(nil), freeze: T.unsafe(nil), frozen_string_literal: T.unsafe(nil), line: T.unsafe(nil), main_script: T.unsafe(nil), partial_script: T.unsafe(nil), raise_error: T.unsafe(nil), scopes: T.unsafe(nil), version: T.unsafe(nil)); end

  sig { params(filepath: ::T.any(String, Pathname, IO), attach_comments: ::T::Boolean, command_line: String, encoding: ::T.any(Encoding, FalseClass), freeze: ::T::Boolean, frozen_string_literal: ::T::Boolean, line: Integer, main_script: ::T::Boolean, partial_script: ::T::Boolean, raise_error: ::T.any(Symbol, TrueClass), scopes: T::Array[T::Array[Symbol]], version: String).returns(::T::Boolean) }
  def self.parse_file_failure?(filepath, attach_comments: T.unsafe(nil), command_line: T.unsafe(nil), encoding: T.unsafe(nil), freeze: T.unsafe(nil), frozen_string_literal: T.unsafe(nil), line: T.unsafe(nil), main_script: T.unsafe(nil), partial_script: T.unsafe(nil), raise_error: T.unsafe(nil), scopes: T.unsafe(nil), version: T.unsafe(nil)); end
end
