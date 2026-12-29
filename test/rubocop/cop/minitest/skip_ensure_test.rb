# frozen_string_literal: true

require_relative '../../../test_helper'

class SkipEnsureTest < RuboCop::TestCase
  def test_registers_offense_when_using_skip_in_the_method_body
    assert_offense(<<~RUBY)
      def test_skip
        skip 'This test is skipped.'

        assert 'foo'.present?
      ensure
      ^^^^^^ `ensure` is called even though the test is skipped.
        do_something
      end
    RUBY
  end

  def test_registers_offense_when_not_using_skip_in_the_method_body
    assert_no_offenses(<<~RUBY)
      def test_skip
        skip 'This test is skipped.'

        begin
          assert 'foo'.present?
        ensure
          do_something
        end
      end
    RUBY
  end

  def test_does_not_register_offense_when_not_using_ensure
    assert_no_offenses(<<~RUBY)
      def test_skip
        skip 'This test is skipped.'

        assert 'foo'.present?

        do_something
      end
    RUBY
  end

  def test_does_not_register_offense_when_not_using_skip
    assert_no_offenses(<<~RUBY)
      def test_skip
        assert 'foo'.present?
      ensure
        do_something
      end
    RUBY
  end

  def test_registers_offense_when_using_skip_with_condition_but_the_condition_is_not_used_in_ensure
    assert_offense(<<~RUBY)
      def test_conditional_skip
        skip 'This test is skipped.' if condition

        assert do_something
      ensure
      ^^^^^^ `ensure` is called even though the test is skipped.
        do_teardown
      end
    RUBY
  end

  def test_registers_offense_when_ensure_runs_under_the_same_condition_as_skip
    assert_offense(<<~RUBY)
      def test_conditional_skip
        skip 'This test is skipped.' if condition

        assert do_something
      ensure
      ^^^^^^ `ensure` is called even though the test is skipped.
        if condition
          do_teardown
        end
      end
    RUBY
  end

  def test_does_not_register_offense_when_ensure_runs_under_the_negated_condition_of_skip
    assert_no_offenses(<<~RUBY)
      def test_conditional_skip
        skip 'This test is skipped.' if condition

        assert do_something
      ensure
        unless condition
          do_teardown
        end
      end
    RUBY
  end

  def test_does_not_register_offense_when_ensure_runs_under_the_negated_condition_of_skip_with_modifiers
    assert_no_offenses(<<~RUBY)
      def test_conditional_skip
        skip 'This test is skipped.' if condition

        assert do_something
      ensure
        do_teardown unless condition
      end
    RUBY
  end

  def test_does_not_register_offense_when_ensure_runs_under_the_negated_condition_of_skip_unless
    assert_no_offenses(<<~RUBY)
      def test_conditional_skip
        skip 'This test is skipped.' unless condition

        assert do_something
      ensure
        do_teardown if condition
      end
    RUBY
  end

  def test_registers_offense_when_ensure_runs_under_the_same_condition_as_skip_unless
    assert_offense(<<~RUBY)
      def test_conditional_skip
        skip 'This test is skipped.' unless condition

        assert do_something
      ensure
      ^^^^^^ `ensure` is called even though the test is skipped.
        do_teardown unless condition
      end
    RUBY
  end

  def test_does_not_register_offense_when_skip_is_in_else_branch_and_ensure_runs_under_its_condition
    assert_no_offenses(<<~RUBY)
      def test_conditional_skip
        if condition
          do_setup
        else
          skip 'This test is skipped.'
        end

        assert do_something
      ensure
        do_teardown if condition
      end
    RUBY
  end

  def test_registers_offense_when_ensure_with_negated_condition_of_skip_has_else_branch
    assert_offense(<<~RUBY)
      def test_conditional_skip
        skip 'This test is skipped.' if condition

        assert do_something
      ensure
      ^^^^^^ `ensure` is called even though the test is skipped.
        unless condition
          do_teardown
        else
          do_other_teardown
        end
      end
    RUBY
  end

  def test_registers_offense_when_ensure_uses_ternary_operator_with_the_condition_of_skip
    assert_offense(<<~RUBY)
      def test_conditional_skip
        skip 'This test is skipped.' if condition

        assert do_something
      ensure
      ^^^^^^ `ensure` is called even though the test is skipped.
        condition ? do_other_teardown : do_teardown
      end
    RUBY
  end

  def test_does_not_register_offense_when_using_and_operator_skip_and_ensure_runs_under_the_negated_condition
    assert_no_offenses(<<~RUBY)
      def test_conditional_skip
        condition && skip('This test is skipped.')

        assert do_something
      ensure
        do_teardown unless condition
      end
    RUBY
  end

  def test_does_not_register_offense_when_using_and_keyword_skip_and_ensure_runs_under_the_negated_condition
    assert_no_offenses(<<~RUBY)
      def test_conditional_skip
        condition and skip('This test is skipped.')

        assert do_something
      ensure
        do_teardown unless condition
      end
    RUBY
  end

  def test_registers_offense_when_using_and_operator_skip_and_ensure_runs_under_the_same_condition
    assert_offense(<<~RUBY)
      def test_conditional_skip
        condition && skip('This test is skipped.')

        assert do_something
      ensure
      ^^^^^^ `ensure` is called even though the test is skipped.
        do_teardown if condition
      end
    RUBY
  end

  def test_does_not_register_offense_when_using_or_operator_skip_and_ensure_runs_under_the_negated_condition
    assert_no_offenses(<<~RUBY)
      def test_conditional_skip
        condition || skip('This test is skipped.')

        assert do_something
      ensure
        do_teardown if condition
      end
    RUBY
  end

  def test_registers_offense_when_skip_is_on_the_left_hand_side_of_and_operator
    assert_offense(<<~RUBY)
      def test_skip
        skip('This test is skipped.') && condition

        assert do_something
      ensure
      ^^^^^^ `ensure` is called even though the test is skipped.
        do_teardown unless condition
      end
    RUBY
  end

  def test_does_not_register_offense_when_ensure_uses_or_operator_with_the_negated_condition_of_skip
    assert_no_offenses(<<~RUBY)
      def test_conditional_skip
        skip 'This test is skipped.' if condition

        assert do_something
      ensure
        condition || do_teardown
      end
    RUBY
  end

  def test_registers_offense_when_ensure_uses_and_operator_with_the_same_condition_as_skip
    assert_offense(<<~RUBY)
      def test_conditional_skip
        skip 'This test is skipped.' if condition

        assert do_something
      ensure
      ^^^^^^ `ensure` is called even though the test is skipped.
        condition && do_teardown
      end
    RUBY
  end

  def test_registers_offense_when_ensure_runs_under_a_different_condition_from_skip
    assert_offense(<<~RUBY)
      def test_conditional_skip
        skip 'This test is skipped.' if condition

        assert do_something
      ensure
      ^^^^^^ `ensure` is called even though the test is skipped.
        do_teardown unless other_condition
      end
    RUBY
  end

  def test_does_not_register_offense_when_using_skip_in_rescue
    assert_no_offenses(<<~RUBY)
      def test_skip_is_used_in_rescue
        do_setup

        assert do_something
      rescue
        skip 'This test is skipped.'
      ensure
        do_teardown
      end
    RUBY
  end

  def test_registers_offense_when_using_skip_with_receiver
    assert_no_offenses(<<~RUBY)
      def test_skip_with_receiver
        obj.skip 'This test is skipped.'

        assert 'foo'.present?
      ensure
        do_something
      end
    RUBY
  end

  def test_registers_no_offese_when_ensure_only
    assert_no_offenses(<<~RUBY)
      def test_ensure_only
      ensure
        do_something
      end
    RUBY
  end

  def test_registers_offense_when_unconditional_skip_with_if_in_ensure
    assert_offense(<<~RUBY)
      def test_skip
        skip 'This test is skipped.'

        assert do_something
      ensure
      ^^^^^^ `ensure` is called even though the test is skipped.
        do_teardown if condition
      end
    RUBY
  end

  def test_registers_offense_when_unconditional_skip_with_unless_in_ensure
    assert_offense(<<~RUBY)
      def test_skip
        skip 'This test is skipped.'

        assert do_something
      ensure
      ^^^^^^ `ensure` is called even though the test is skipped.
        do_teardown unless condition
      end
    RUBY
  end

  def test_does_not_register_offense_when_ensure_is_empty
    assert_no_offenses(<<~RUBY)
      def test_skip
        skip 'This test is skipped.'

        assert do_something
      ensure
      end
    RUBY
  end
end
