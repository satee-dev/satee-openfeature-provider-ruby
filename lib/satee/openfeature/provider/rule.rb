# frozen_string_literal: true

module Satee
  module OpenFeature
    class Provider
      # One targeting rule. kind is :one_of, which only a string can match, or :contains, which a list can match too.
      # values is a Set, so matching never scans them.
      class Rule < Data.define(:kind, :attribute, :values)
        TARGETING_KEY = "targetingKey"
        private_constant :TARGETING_KEY

        # An attribute of any other type matches nothing and is never an error.
        def matches?(context)
          case (attribute == TARGETING_KEY) ? context.targeting_key : context.field(attribute)
          in String => string then value?(string)
          in Array => entries if kind == :contains then entries.any? { |entry| value?(entry) }
          else false
          end
        end

        private

        def value?(entry)
          values.include?(ContextString.utf8(entry))
        end
      end
    end
  end
end
