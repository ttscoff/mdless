# frozen_string_literal: true
module CLIMarkdown
  module Theme
    THEME_DEFAULTS = {
      'metadata' => {
        'border' => 'd blue on_black',
        'marker' => 'd black on_black',
        'color' => 'd white on_black'
      },
      'emphasis' => {
        'bold' => 'b intense_white',
        'bold_character' => '',
        'italic' => 'i',
        'italic_character' => '_',
        'bold-italic' => 'b i'
      },
      'highlight' => 'b black on_yellow',
      'h1' => {
        'color' => 'b yellow',
        'pad' => 'yellow',
        'pad_char' => ''
      },
      'h2' => {
        'color' => 'intense_magenta',
        'pad' => 'intense_magenta',
        'pad_char' => ''
      },
      'h3' => {
        'color' => 'b cyan'
      },
      'h4' => {
        'color' => 'b blue'
      },
      'h5' => {
        'color' => 'b i intense_blue'
      },
      'h6' => {
        'color' => 'b intense_red'
      },
      'link' => {
        'brackets' => 'b black',
        'text' => 'u b blue',
        'url' => 'cyan'
      },
      'image' => {
        'bang' => 'red',
        'brackets' => 'b black',
        'title' => 'cyan',
        'url' => 'u yellow'
      },
      'list' => {
        'ul_char' => '*',
        'bullet' => 'b intense_red',
        'number' => 'b intense_blue',
        'color' => 'intense_white'
      },
      'footnote' => {
        'brackets' => 'b black on_black',
        'caret' => 'b yellow on_black',
        'title' => 'x yellow on_black',
        'note' => 'u white on_black'
      },
      'code_span' => {
        'marker' => 'b white',
        'color' => 'b white on_intense_black',
        'character' => '`'
      },
      'code_block' => {
        'marker' => 'intense_black',
        'character' => '>',
        'bg' => 'on_black',
        'color' => 'white on_black',
        'border' => 'blue',
        'title' => 'magenta',
        'eol' => 'intense_black on_black',
        'pygments_theme' => 'monokai'
      },
      'blockquote' => {
        'marker' => {
          'character' => '>',
          'color' => 'yellow'
        },
        'color' => 'b white'
      },
      'dd' => {
        'term' => 'black on_white',
        'marker' => 'd red',
        'color' => 'b white'
      },
      'hr' => {
        'color' => 'd white'
      },
      'table' => {
        'border' => 'd black',
        'header' => 'yellow',
        'divider' => 'b black',
        'color' => 'white',
        'bg' => 'on_black'
      },
      'html' => {
        'brackets' => 'd yellow on_black',
        'color' => 'yellow on_black'
      },
      'math' => {
        'brackets' => 'b black',
        'equation' => 'b blue'
      },
      'super' => 'b green',
      'deletion' => 'strikethrough red',
      'text' => 'white',
      'at_tags' => {
        'tag' => 'magenta',
        'value' => 'b white'
      },
      'taskpaper' => {
        'marker' => 'b white',
        'project' => 'b green',
        'task' => 'white',
        'note' => 'd white'
      }
    }.freeze

    BUNDLED_THEMES_DIR = File.expand_path('themes', __dir__)

    def bundled_themes
      return [] unless File.directory?(BUNDLED_THEMES_DIR)

      Dir.glob(File.join(BUNDLED_THEMES_DIR, '*.theme'))
         .map { |f| File.basename(f, '.theme') }
         .sort
    end

    def bundled_theme_file(theme)
      return nil unless theme && !theme.strip.empty?

      name = theme.strip.sub(/\.theme\z/i, '')
      return nil unless File.basename(name) == name

      [name, name.downcase].uniq.each do |candidate|
        path = File.join(BUNDLED_THEMES_DIR, "#{candidate}.theme")
        return path if File.exist?(path)
      end
      nil
    end

    def load_theme_file(theme_file)
      raise "Theme #{theme_file} doesn't exist" unless File.exist?(theme_file)

      begin
        theme_contents = IO.read(theme_file)
        new_theme = YAML.load(theme_contents)
        theme = THEME_DEFAULTS.deep_merge(new_theme)
        # # write merged theme back in case there are new keys since
        # # last updated
        # File.open(theme_file,'w') {|f|
        #   f.puts theme.to_yaml
        # }
      rescue StandardError => e
        MDLess.log.warn('Error merging user theme')
        warn e
        warn e.backtrace
        theme = THEME_DEFAULTS
        if File.basename(theme_file) =~ /mdless\.theme/
          FileUtils.rm(theme_file)
          MDLess.log.info("Rewriting default theme file to #{theme_file}")
          File.open(theme_file, 'w') { |f| f.puts theme.to_yaml }
        end
      end
      theme
    end

    def load_theme(theme)
      config_dir = File.expand_path('~/.config/mdless')
      default_theme_file = File.join(config_dir, 'mdless.theme')

      unless File.directory?(config_dir)
        MDLess.log.info("Creating config directory at #{config_dir}")
        FileUtils.mkdir_p(config_dir)
      end

      if theme =~ /\Adefault(\.theme)?\z/i || !theme
        theme_file = default_theme_file
      else
        theme_filename = theme.strip.sub(/(\.theme)?\z/i, '.theme')
        user_theme_file = File.join(config_dir, theme_filename)
        theme_file = if File.exist?(user_theme_file)
                       user_theme_file
                     elsif (bundled = bundled_theme_file(theme))
                       MDLess.log.info("Loading bundled theme #{theme}")
                       bundled
                     else
                       user_theme_file
                     end
      end

      unless File.exist?(theme_file)
        if File.exist?(default_theme_file)
          MDLess.log.info('Specified theme not found, using default')
          theme_file = default_theme_file
        else
          theme = THEME_DEFAULTS
          MDLess.log.info("Writing fresh theme file to #{theme_file}")
          File.open(theme_file, 'w') { |f| f.puts theme.to_yaml }
        end
      end

      load_theme_file(theme_file)
    end
  end
end
