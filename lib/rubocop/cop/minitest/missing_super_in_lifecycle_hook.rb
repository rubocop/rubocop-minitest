# frozen_string_literal: true

module RuboCop
  module Cop
    module Minitest
      # Checks that lifecycle hooks call `super`.
      #
      # Minitest's lifecycle hooks are ordinary methods, so a hook defined in a test
      # class replaces any hook of the same name from its superclass or from an
      # included module. If it does not call `super`, those hooks never run, which
      # silently skips their setup or cleanup and lets state leak between tests.
      #
      # @example
      #   # bad
      #   class FooTest < Minitest::Test
      #     include MyHelper
      #
      #     def setup
      #       do_something
      #     end
      #
      #     def teardown
      #       clean_something
      #     end
      #   end
      #
      #   # good
      #   class FooTest < Minitest::Test
      #     include MyHelper
      #
      #     def setup
      #       super
      #       do_something
      #     end
      #
      #     def teardown
      #       clean_something
      #       super
      #     end
      #   end
      #
      class MissingSuperInLifecycleHook < Base
        include MinitestExplorationHelpers

        MSG = 'Call `super` in `%<hook>s` so that inherited and included hooks still run.'

        def on_class(class_node)
          return unless test_class?(class_node)

          lifecycle_hooks(class_node).each do |hook_node|
            next if calls_super?(hook_node)

            range = hook_node.loc.keyword.join(hook_node.loc.name)
            add_offense(range, message: format(MSG, hook: hook_node.method_name))
          end
        end

        private

        def calls_super?(hook_node)
          hook_node.each_descendant(:super, :zsuper).any?
        end
      end
    end
  end
end
