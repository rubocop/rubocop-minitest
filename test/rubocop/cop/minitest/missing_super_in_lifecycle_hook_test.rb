# frozen_string_literal: true

require_relative '../../../test_helper'

class MissingSuperInLifecycleHookTest < RuboCop::TestCase
  def test_registers_offense_when_setup_does_not_call_super
    assert_offense(<<~RUBY)
      class FooTest < Minitest::Test
        def setup
        ^^^^^^^^^ Call `super` in `setup` so that inherited and included hooks still run.
          do_something
        end
      end
    RUBY
  end

  def test_registers_offense_when_teardown_does_not_call_super
    assert_offense(<<~RUBY)
      class FooTest < Minitest::Test
        def teardown
        ^^^^^^^^^^^^ Call `super` in `teardown` so that inherited and included hooks still run.
          clean_something
        end
      end
    RUBY
  end

  def test_registers_offense_for_every_lifecycle_hook_without_super
    assert_offense(<<~RUBY)
      class FooTest < Minitest::Test
        def before_setup; end
        ^^^^^^^^^^^^^^^^ Call `super` in `before_setup` so that inherited and included hooks still run.
        def after_setup; end
        ^^^^^^^^^^^^^^^ Call `super` in `after_setup` so that inherited and included hooks still run.
        def before_teardown; end
        ^^^^^^^^^^^^^^^^^^^ Call `super` in `before_teardown` so that inherited and included hooks still run.
        def after_teardown; end
        ^^^^^^^^^^^^^^^^^^ Call `super` in `after_teardown` so that inherited and included hooks still run.
      end
    RUBY
  end

  def test_registers_offense_for_empty_hook
    assert_offense(<<~RUBY)
      class FooTest < Minitest::Test
        def setup
        ^^^^^^^^^ Call `super` in `setup` so that inherited and included hooks still run.
        end
      end
    RUBY
  end

  def test_registers_offense_when_hook_is_the_only_method_in_class
    assert_offense(<<~RUBY)
      class FooTest < Minitest::Test
        def setup; do_something; end
        ^^^^^^^^^ Call `super` in `setup` so that inherited and included hooks still run.
      end
    RUBY
  end

  def test_does_not_register_offense_when_hooks_call_super
    assert_no_offenses(<<~RUBY)
      class FooTest < Minitest::Test
        def setup
          super
          do_something
        end

        def teardown
          clean_something
          super
        end
      end
    RUBY
  end

  def test_does_not_register_offense_when_super_has_arguments
    assert_no_offenses(<<~RUBY)
      class FooTest < Minitest::Test
        def setup
          super()
          do_something
        end
      end
    RUBY
  end

  def test_does_not_register_offense_when_super_is_nested
    assert_no_offenses(<<~RUBY)
      class FooTest < Minitest::Test
        def teardown
          clean_something
        ensure
          super
        end
      end
    RUBY
  end

  def test_does_not_register_offense_for_non_hook_methods
    assert_no_offenses(<<~RUBY)
      class FooTest < Minitest::Test
        def test_something
          assert foo
        end

        def helper
          do_something
        end
      end
    RUBY
  end

  def test_does_not_register_offense_for_block_hooks
    assert_no_offenses(<<~RUBY)
      class FooTest < ActiveSupport::TestCase
        setup do
          do_something
        end

        teardown do
          clean_something
        end
      end
    RUBY
  end

  def test_checks_only_test_classes
    assert_no_offenses(<<~RUBY)
      class Foo
        def setup
          do_something
        end
      end
    RUBY
  end
end
