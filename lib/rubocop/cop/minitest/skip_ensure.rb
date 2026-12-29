# frozen_string_literal: true

module RuboCop
  module Cop
    module Minitest
      # Checks that code in an `ensure` block does not run when the test is skipped.
      # If `skip` is conditional, the `ensure` block must also be conditional,
      # using the negation of the skip condition so that it runs only when the test runs.
      #
      # On the other hand, `skip` used inside a `rescue` clause is accepted,
      # because the `ensure` block may serve as teardown for resources created in the `begin` setup.
      #
      # @example
      #
      #   # bad
      #   def test_skip
      #     skip 'This test is skipped.'
      #
      #     assert 'foo'.present?
      #   ensure
      #     do_something
      #   end
      #
      #   # bad
      #   def test_conditional_skip
      #     skip 'This test is skipped.' if condition
      #
      #     assert do_something
      #   ensure
      #     do_teardown
      #   end
      #
      #   # good
      #   def test_skip
      #     skip 'This test is skipped.'
      #
      #     begin
      #       assert 'foo'.present?
      #     ensure
      #       do_something
      #     end
      #   end
      #
      #   # good
      #   def test_conditional_skip
      #     skip 'This test is skipped.' if condition
      #
      #     assert do_something
      #   ensure
      #     unless condition
      #       do_teardown
      #     end
      #   end
      #
      #   # good
      #   def test_skip_is_used_in_rescue
      #     do_setup
      #     assert do_something
      #   rescue
      #     skip 'This test is skipped.'
      #   ensure
      #     do_teardown
      #   end
      #
      class SkipEnsure < Base
        MSG = '`ensure` is called even though the test is skipped.'

        def on_ensure(node)
          return unless node.branch

          skip = find_skip(node)

          return if skip.nil? || use_skip_in_rescue?(skip) || valid_conditional_skip?(skip, node)

          add_offense(node.loc.keyword)
        end

        private

        def find_skip(node)
          return unless (body = node.node_parts.first)

          body.descendants.detect { |n| n.send_type? && n.receiver.nil? && n.method?(:skip) }
        end

        def use_skip_in_rescue?(skip_method)
          skip_method.ancestors.detect(&:rescue_type?)
        end

        def valid_conditional_skip?(skip_method, ensure_node)
          skip_condition, skipped_when_truthy = find_skip_condition(skip_method)
          teardown_condition, teardown_when_truthy, teardown_when_falsy = conditional_branches(ensure_node.branch)
          return false if skip_condition.nil? || skip_condition != teardown_condition

          skipped_when_truthy ? teardown_when_truthy.nil? : teardown_when_falsy.nil?
        end

        def find_skip_condition(skip_method)
          child = skip_method

          skip_method.each_ancestor do |node|
            if node.if_type? && !node.condition.equal?(child)
              return [node.condition, conditional_branches(node)[1].equal?(child)]
            elsif node.type?(:and, :or) && node.rhs.equal?(child)
              return [node.lhs, node.and_type?]
            end

            child = node
          end

          nil
        end

        def conditional_branches(node)
          if node.if_type?
            node.children
          elsif node.and_type?
            [node.lhs, node.rhs, nil]
          elsif node.or_type?
            [node.lhs, nil, node.rhs]
          end
        end
      end
    end
  end
end
