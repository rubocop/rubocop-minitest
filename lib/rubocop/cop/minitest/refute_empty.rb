# frozen_string_literal: true

module RuboCop
  module Cop
    module Minitest
      # Enforces to use `refute_empty` instead of using `refute(object.empty?)`.
      #
      # Calls with safe navigation are ignored, because `refute_empty` fails when the object is `nil`.
      #
      # @example
      #   # bad
      #   refute(object.empty?)
      #   refute(object.empty?, 'message')
      #
      #   # good
      #   refute_empty(object)
      #   refute_empty(object, 'message')
      #
      class RefuteEmpty < Base
        extend MinitestCopRule

        define_rule :refute, target_method: :empty?

        remove_method :on_send
        def on_send(node)
          return unless node.method?(:refute)
          return unless node.first_argument.respond_to?(:method?) && node.first_argument.method?(:empty?)
          return if node.first_argument.csend_type? || node.first_argument.arguments.any?

          add_offense(node, message: offense_message(node.arguments)) do |corrector|
            autocorrect(corrector, node, node.arguments)
          end
        end
      end
    end
  end
end
