# frozen_string_literal: true

module Satee
  module OpenFeature
    class Provider
      # A targeted flag has rules, and is on for whoever any of them matches. share is the percentage of targeting keys
      # a flag is on for otherwise, and nil without a rollout. A plain flag has neither.
      class Flag < Data.define(:enabled, :variant, :share, :rules)
        def initialize(enabled:, variant:, share: nil, rules: [])
          super
        end

        def plain? = share.nil? && rules.empty?

        def value = variant == "on"
      end
    end
  end
end
