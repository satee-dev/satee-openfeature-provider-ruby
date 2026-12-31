# frozen_string_literal: true

module Satee
  module OpenFeature
    class Provider
      # One targeting rule. kind is :one_of, which only a string can match, or :contains, which a list can match too.
      # values is a Set, so matching never scans them.
      Rule = Data.define(:kind, :attribute, :values)
    end
  end
end
