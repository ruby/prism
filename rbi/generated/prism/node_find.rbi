# typed: true

module Prism
  # Finds the Prism AST node corresponding to a given Method, UnboundMethod,
  # Proc, or Thread::Backtrace::Location.
  #
  # This module is autoloaded so that programs that don't use Prism.find don't
  # pay for its definition.
  module NodeFind
    # Whether or not it is safe to rely on the AST structure if we reparse.
    AST_VERSION_MATCH = T.let(nil, ::T::Boolean)

    # A wrapper around RubyVM::InstructionSequence that exposes the metadata.
    class ISeq
      sig { returns(::T.nilable(Symbol)) }
      attr_reader :parser

      sig { returns(::T.nilable(Integer)) }
      attr_reader :source_hash

      sig { returns(::T.nilable(Integer)) }
      attr_reader :node_id

      sig { returns(::T.nilable([Integer, Integer, Integer, Integer])) }
      attr_reader :code_location

      sig { returns(::T.nilable(T::Array[String])) }
      attr_reader :script_lines

      sig { params(callable: ::T.any(Method, UnboundMethod, Proc, Thread::Backtrace::Location)).returns(::T.nilable(ISeq)) }
      def self.of(callable); end

      sig { params(iseq: RubyVM::InstructionSequence).void }
      def initialize(iseq); end
    end

    # Find the node for the given callable or backtrace location.
    sig { params(callable: ::T.any(Method, UnboundMethod, Proc, Thread::Backtrace::Location)).returns(::T.nilable(Node)) }
    def self.find(callable); end

    # Find the node at the given location in the parse result.
    sig { params(parse_result: ParseResult, start_line: Integer, start_column: Integer, end_line: Integer, end_column: Integer).returns(::T.nilable(Node)) }
    def self.location_find(parse_result, start_line, start_column, end_line, end_column); end

    # Find the node for the given callable using the #source_range.
    sig { params(callable: ::T.any(Method, UnboundMethod, Proc, Thread::Backtrace::Location), parse_result: ::T.nilable(ParseResult)).returns(::T.nilable(Node)) }
    def self.source_range_find(callable, parse_result); end

    # Find the node for the given callable using its RubyVM syntax tree.
    sig { params(node: RubyVM::AbstractSyntaxTree::Node, parse_result: ParseResult).returns(::T.nilable(Node)) }
    def self.rubyvm_ast_find(node, parse_result); end

    # Parse the callable's source and locate its node using the ISeq header.
    sig { params(parse_result: ParseResult, iseq: ISeq).returns(::T.nilable(Node)) }
    def self.rubyvm_iseq_of_find(parse_result, iseq); end

    # Finds a callable by the source range recorded in its instruction sequence.
    sig { params(parse_result: ParseResult, iseq: ISeq).returns(::T.nilable(Node)) }
    def self.rubyvm_code_location_find(parse_result, iseq); end

    # Find the node for the given backtrace location using node_id.
    sig { params(location: Thread::Backtrace::Location, parse_result: ParseResult).returns(::T.nilable(Node)) }
    def self.rubyvm_backtrace_location_find(location, parse_result); end

    # Find the node for the given method by matching on name and line.
    sig { params(callable: ::T.any(Method, UnboundMethod), parse_result: ::T.nilable(ParseResult)).returns(::T.nilable(Node)) }
    def self.line_method_find(callable, parse_result); end

    # Find the node for the given lambda by matching on line.
    sig { params(callable: Proc, parse_result: ::T.nilable(ParseResult)).returns(::T.nilable(Node)) }
    def self.line_lambda_find(callable, parse_result); end

    # Find the node for the given proc by matching on line.
    sig { params(callable: Proc, parse_result: ::T.nilable(ParseResult)).returns(::T.nilable(Node)) }
    def self.line_proc_find(callable, parse_result); end

    # Find the node for the given backtrace location by matching on line.
    sig { params(location: Thread::Backtrace::Location, parse_result: ::T.nilable(ParseResult)).returns(::T.nilable(Node)) }
    def self.line_backtrace_location_find(location, parse_result); end
  end
end
