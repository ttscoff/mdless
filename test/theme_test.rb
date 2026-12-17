require 'test_helper'
require 'tmpdir'
require 'yaml'
require 'mdless'

class ThemeTest < Test::Unit::TestCase
  def setup
    @orig_home = ENV['HOME']
    @tmpdir = Dir.mktmpdir('mdless-theme-test')
    ENV['HOME'] = @tmpdir
    MDLess.log.level = Logger::FATAL
    MDLess.instance_variable_set(:@theme, nil)
  end

  def teardown
    ENV['HOME'] = @orig_home
    FileUtils.rm_rf(@tmpdir) if @tmpdir && Dir.exist?(@tmpdir)
    MDLess.instance_variable_set(:@theme, nil)
  end

  def test_bundled_themes_lists_brett
    assert_includes MDLess.bundled_themes, 'brett'
  end

  def test_default_theme_uses_new_defaults
    theme = MDLess.load_theme('default')

    assert_equal 'b intense_white', theme['emphasis']['bold']
    assert_equal '', theme['emphasis']['bold_character']
    assert_equal 'i', theme['emphasis']['italic']
    assert_equal '_', theme['emphasis']['italic_character']
    assert_equal 'b i', theme['emphasis']['bold-italic']
    assert_equal 'b black on_yellow', theme['highlight']
    assert_equal 'b yellow', theme['h1']['color']
    assert_equal 'yellow', theme['h1']['pad']
    assert_equal '', theme['h1']['pad_char']
    assert_equal 'intense_magenta', theme['h2']['color']
    assert_equal 'intense_magenta', theme['h2']['pad']
    assert_equal '', theme['h2']['pad_char']
    assert_equal 'b cyan', theme['h3']['color']
    assert_equal 'b blue', theme['h4']['color']
    assert_equal 'b i intense_blue', theme['h5']['color']
    assert_equal 'b intense_red', theme['h6']['color']
    assert File.exist?(File.join(@tmpdir, '.config', 'mdless', 'mdless.theme'))
  end

  def test_load_bundled_brett_theme
    theme = MDLess.load_theme('brett')

    assert_equal 'b', theme['emphasis']['bold']
    assert_equal '**', theme['emphasis']['bold_character']
    assert_equal 'u i', theme['emphasis']['italic']
    assert_equal '_', theme['emphasis']['italic_character']
    assert_equal 'b u i', theme['emphasis']['bold-italic']
    assert_equal 'b black on_yellow', theme['highlight']
    assert_equal 'b intense_black on_white', theme['h1']['color']
    assert_equal 'd black on_white', theme['h1']['pad']
    assert_equal '=', theme['h1']['pad_char']
    assert_equal 'b white on_intense_black', theme['h2']['color']
    assert_equal 'd white on_intense_black', theme['h2']['pad']
    assert_equal '-', theme['h2']['pad_char']
    assert_equal 'u b yellow', theme['h3']['color']
    assert_equal 'u yellow', theme['h4']['color']
    assert_equal 'b white', theme['h5']['color']
    assert_equal 'b white', theme['h6']['color']

    # Unspecified keys still inherit from THEME_DEFAULTS
    assert_equal CLIMarkdown::Theme::THEME_DEFAULTS['text'], theme['text']
    assert_equal CLIMarkdown::Theme::THEME_DEFAULTS['link'], theme['link']
  end

  def test_load_bundled_theme_case_insensitive_and_with_extension
    assert_equal 'b intense_black on_white', MDLess.load_theme('BRETT')['h1']['color']
    assert_equal 'b intense_black on_white', MDLess.load_theme('brett.theme')['h1']['color']
  end

  def test_user_theme_overrides_bundled_theme
    config_dir = File.join(@tmpdir, '.config', 'mdless')
    FileUtils.mkdir_p(config_dir)
    File.write(File.join(config_dir, 'brett.theme'), YAML.dump('h1' => { 'color' => 'b green' }))

    theme = MDLess.load_theme('brett')
    assert_equal 'b green', theme['h1']['color']
    # Falls back to THEME_DEFAULTS for keys not in the user override
    assert_equal CLIMarkdown::Theme::THEME_DEFAULTS['h3']['color'], theme['h3']['color']
  end

  def test_unknown_theme_falls_back_to_default
    MDLess.load_theme('default')
    theme = MDLess.load_theme('does-not-exist')
    assert_equal CLIMarkdown::Theme::THEME_DEFAULTS['h1'], theme['h1']
  end

  def test_bundled_theme_file_rejects_path_traversal
    assert_nil MDLess.bundled_theme_file('../version')
    assert_nil MDLess.bundled_theme_file('../../README')
  end
end
