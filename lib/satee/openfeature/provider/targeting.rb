# frozen_string_literal: true

module Satee
  module OpenFeature
    class Provider
      # What a flag's targeting says. Each form is accepted written in exactly one way, so every provider evaluates a
      # flag the same way or refuses its file, and no other JSON Logic from a file ever runs.
      class Targeting < Data.define(:rules, :share)
        ATTRIBUTE = /\A[A-Za-z_][A-Za-z0-9_-]{0,63}\z/
        ENTRY = {"var" => ""}.freeze
        private_constant :ATTRIBUTE, :ENTRY

        # Nil for anything but the accepted forms.
        def self.parse(targeting)
          share = parse_share(targeting)
          return new(rules: [], share:) if share

          elements = operand(targeting, "if")
          return unless elements.is_a?(Array) && elements.size >= 3 && elements.size.odd?

          *pairs, last = elements
          share = parse_share(last)
          return unless last.nil? || share

          rules = pairs.each_slice(2).map { |condition, variant| parse_rule(condition) if variant == "on" }
          new(rules: rules.compact.freeze, share:) if rules.all?
        end

        def self.parse_share(rollout)
          case operand(rollout, "fractional")
          in [["on", Integer => on], ["off", Integer => off]] if on >= 0 && off >= 0 && on + off == 100 then on
          else nil
          end
        end

        def self.parse_rule(condition)
          case [operand(condition, "in"), operand(condition, "some")]
          in [[variable, values], nil] then build_rule(:one_of, variable, values)
          in [nil, [list, any]] then parse_contains(list, any)
          else nil
          end
        end

        def self.parse_contains(list, any)
          case [operand(list, "merge"), operand(any, "or")]
          in [[variable], Array => comparisons]
            build_rule(:contains, variable, comparisons.map { |comparison| compared_value(comparison) })
          else nil
          end
        end

        def self.compared_value(comparison)
          case operand(comparison, "===")
          in [entry, value] if entry == ENTRY then value
          else nil
          end
        end

        def self.build_rule(kind, variable, values)
          attribute = operand(variable, "var")
          return unless attribute.is_a?(String) && attribute.ascii_only? && attribute.match?(ATTRIBUTE)
          return unless values.is_a?(Array) && values.any?
          return unless values.all? { |value| value.is_a?(String) && !value.empty? }

          Rule.new(kind:, attribute:, values: values.to_set.freeze)
        end

        # What a JSON Logic operator is applied to, or nil unless it is the object's only key.
        def self.operand(object, operator)
          object[operator] if object.is_a?(Hash) && object.keys == [operator]
        end
        private_class_method :new, :parse_share, :parse_rule, :parse_contains, :compared_value, :build_rule, :operand
      end
    end
  end
end
