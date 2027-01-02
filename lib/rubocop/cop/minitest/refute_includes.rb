# frozen_string_literal: true

module RuboCop
  module Cop
    module Minitest
      # Enforces the test to use `refute_includes`
      # instead of using `refute(collection.include?(object))`.
      #
      # Calls with safe navigation are ignored, because `refute_includes` fails when the collection is `nil`.
      #
      # @example
      #   # bad
      #   refute(collection.include?(object))
      #   refute(collection.include?(object), 'message')
      #
      #   # good
      #   refute_includes(collection, object)
      #   refute_includes(collection, object, 'message')
      #
      class RefuteIncludes < Base
        extend MinitestCopRule

        define_rule :refute, target_method: %i[include? member?], preferred_method: :refute_includes,
                             ignore_safe_navigation: true
      end
    end
  end
end
