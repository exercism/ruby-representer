require 'parser'

class GenerateMapping < Parser::AST::Processor
  include Mandate

  def initialize(code)
    @code = code
    @mapping = {}
    super()
  end

  def call
    buffer = Parser::Source::Buffer.new('', source: code)
    builder = RuboCop::AST::BuilderPrism.new
    ast = Prism::Translation::Parser40.new(builder).parse(buffer)
    process(ast)
    mapping
  end

  %i[
    on_def
    on_vasgn
  ].each do |method_name|
    define_method method_name do |node|
      add_loc_name(node)
      super(node)
    end
  end

  #==============#
  # Not yet seen #
  #==============#

  def on_argument(node)
    add_entry(node.source)
  end

  def on_var(node)
    # p "on_var"
    # node.pry
    # super
  end

  # No-op
  # def on_send(node)
  #  #p "send"
  #  #node.pry
  #  super
  # end

  def process_regular_node
    p "regular_node"
    # node.pry
    super
  end

  def on_op_asgn(node)
    p "opasgn"
    # node.pry
    super
  end

  def on_casgn(node)
    p "casgn"
    # node.pry
    super
  end

  def on_defs(node)
    p "defs"
    # node.pry
    super
  end

  def on_numblock(node)
    p "numblock"
    # node.pry
    super
  end

  def process(node)
    return super unless node

    case node.type
    when :class, :module
      add_loc_name(node)
    else
      if node.respond_to?(:method_name)
        case node.method_name
        when :attr_reader, :attr_writer, :attr_accessor
          node.arguments.each do |arg|
            case arg.type
            when :sym
              add_entry(arg.loc.expression.source[1..])
            when :str
              add_entry(arg.value)
            end
            # add_entry(arg)
          end
          # else
          # p "process"
          # node.pry
        end
      end
    end

    super
  end

  def handler_missing(node)
    case node.type
    # noop
    when true, :str, :nil, :int, :sym
      super
    else
      p "handler_missing"
      # node.pry
    end
  end

  private
  attr_reader :code, :mapping

  def add_loc_name(node)
    add_entry(node.loc.name.source)
  end

  def add_entry(token)
    return if mapping.key?(token)

    # The placeholder case should match the token type and case
    mapping[token] = case token[0]
                     when "@"
                       "@placeholder_#{mapping.size}"
                     when "$"
                       "$placeholder_#{mapping.size}"
                     when token[0].capitalize
                       "PLACEHOLDER_#{mapping.size}"
                     else
                       "placeholder_#{mapping.size}"
                     end
  end
end
