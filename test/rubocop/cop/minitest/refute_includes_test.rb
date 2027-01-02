# frozen_string_literal: true

require_relative '../../../test_helper'

class RefuteIncludesTest < RuboCop::TestCase
  def test_registers_offense_when_using_refute_with_include
    assert_offense(<<~RUBY)
      class FooTest < Minitest::Test
        def test_do_something
          refute(collection.include?(object))
          ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Prefer using `refute_includes(collection, object)`.
        end
      end
    RUBY

    assert_correction(<<~RUBY)
      class FooTest < Minitest::Test
        def test_do_something
          refute_includes(collection, object)
        end
      end
    RUBY
  end

  def test_registers_offense_when_using_refute_with_member
    assert_offense(<<~RUBY)
      class FooTest < Minitest::Test
        def test_do_something
          refute(collection.member?(object))
          ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Prefer using `refute_includes(collection, object)`.
        end
      end
    RUBY

    assert_correction(<<~RUBY)
      class FooTest < Minitest::Test
        def test_do_something
          refute_includes(collection, object)
        end
      end
    RUBY
  end

  def test_registers_offense_when_using_refute_with_include_and_message
    assert_offense(<<~RUBY)
      class FooTest < Minitest::Test
        def test_do_something
          refute(collection.include?(object), 'message')
          ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Prefer using `refute_includes(collection, object, 'message')`.
        end
      end
    RUBY

    assert_correction(<<~RUBY)
      class FooTest < Minitest::Test
        def test_do_something
          refute_includes(collection, object, 'message')
        end
      end
    RUBY
  end

  def test_registers_offense_when_using_refute_with_include_and_heredoc_message
    assert_offense(<<~RUBY)
      class FooTest < Minitest::Test
        def test_do_something
          refute(collection.include?(object), <<~MESSAGE
          ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Prefer using `refute_includes(collection, object, <<~MESSAGE)`.
            message
          MESSAGE
          )
        end
      end
    RUBY

    assert_correction(<<~RUBY)
      class FooTest < Minitest::Test
        def test_do_something
          refute_includes(collection, object, <<~MESSAGE
            message
          MESSAGE
          )
        end
      end
    RUBY
  end

  # Redundant parentheses should be removed by `Style/RedundantParentheses` cop.
  def test_does_not_register_offense_when_using_refute_with_include_in_redundant_parentheses
    assert_no_offenses(<<~RUBY)
      class FooTest < Minitest::Test
        def test_do_something
          refute((collection.include?(object)))
        end
      end
    RUBY
  end

  def test_does_not_register_offense_when_using_refute_includes_method
    assert_no_offenses(<<~RUBY)
      class FooTest < Minitest::Test
        def test_do_something
          refute_includes(collection, object)
        end
      end
    RUBY
  end

  def test_does_not_register_offense_when_using_refute_with_non_include_method
    assert_no_offenses(<<~RUBY)
      class FooTest < Minitest::Test
        def test_do_something
          refute(collection.end_with?(string))
        end
      end
    RUBY
  end

  def test_does_not_register_offense_when_using_refute_with_key
    assert_no_offenses(<<~RUBY)
      class FooTest < Minitest::Test
        def test_do_something
          refute(collection.key?(object))
        end
      end
    RUBY
  end

  def test_does_not_register_offense_when_using_refute_with_has_key
    assert_no_offenses(<<~RUBY)
      class FooTest < Minitest::Test
        def test_do_something
          refute(collection.has_key?(object))
        end
      end
    RUBY
  end

  def test_does_not_register_offense_when_using_refute_with_include_and_keyword_argument
    assert_no_offenses(<<~RUBY)
      class FooTest < Minitest::Test
        def test_do_something
          refute(collection.include?(object, some_keyword: true))
        end
      end
    RUBY
  end

  def test_does_not_register_offense_when_using_refute_with_include_and_extra_positional_argument
    assert_no_offenses(<<~RUBY)
      class FooTest < Minitest::Test
        def test_do_something
          refute(collection.include?(object, other))
        end
      end
    RUBY
  end

  def test_does_not_register_offense_when_using_refute_with_include_and_splat_argument
    assert_no_offenses(<<~RUBY)
      class FooTest < Minitest::Test
        def test_do_something
          refute(collection.include?(*array))
        end
      end
    RUBY
  end

  def test_does_not_register_offense_when_using_refute_with_include_and_block_pass
    assert_no_offenses(<<~RUBY)
      class FooTest < Minitest::Test
        def test_do_something
          refute(collection.include?(&block))
        end
      end
    RUBY
  end

  def test_does_not_register_offense_when_using_refute_with_include_and_bare_keyword_argument
    assert_no_offenses(<<~RUBY)
      class FooTest < Minitest::Test
        def test_do_something
          refute(collection.include?(some_keyword: true))
        end
      end
    RUBY
  end

  def test_registers_offense_when_using_refute_with_include_and_explicit_hash_argument
    assert_offense(<<~RUBY)
      class FooTest < Minitest::Test
        def test_do_something
          refute(collection.include?({ key: 1 }))
          ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Prefer using `refute_includes(collection, { key: 1 })`.
        end
      end
    RUBY
  end

  def test_does_not_register_offense_when_using_refute_with_include_and_safe_navigation
    assert_no_offenses(<<~RUBY)
      class FooTest < Minitest::Test
        def test_do_something
          refute(collection&.include?(object))
        end
      end
    RUBY
  end
end
