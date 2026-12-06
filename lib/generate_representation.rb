class GenerateRepresentation
  include Mandate

  initialize_with :code

  def call
    # Normalise it
    normalizer = NamingNormalizer.new(code)
    normalizer.normalize!

    code = normalizer.normalized_code

    # Write it out
    buffer = Parser::Source::Buffer.new('', source: code)
    builder = RuboCop::AST::BuilderPrism.new
    ast = Prism::Translation::Parser40.new(builder).parse(buffer)

    # Slim it down

    [ast, normalizer.mapping]
  end
end
