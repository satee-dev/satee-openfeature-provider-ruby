# frozen_string_literal: true

module Satee
  module OpenFeature
    class Provider
      # A string the host put in the evaluation context: the targeting key or an attribute.
      module ContextString
        # The string as UTF-8, or nil when it is not a String, is empty, or is not valid text. A string in another
        # encoding is transcoded, so the same text gives the same answer whatever encoding the host holds it in. A
        # binary string declares no encoding, so its bytes are read as UTF-8.
        def self.utf8(value)
          return unless String === value && !value.empty?

          text =
            case value.encoding
            when Encoding::UTF_8 then value
            when Encoding::BINARY then String.new(value, encoding: Encoding::UTF_8)
            else value.encode(Encoding::UTF_8)
            end
          text if text.valid_encoding?
        rescue EncodingError
          nil
        end
      end
    end
  end
end
