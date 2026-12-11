require 'bundler/setup'
require 'jekyll'
require 'minitest/autorun'
require 'nokogiri'
require_relative '../_plugins/math_protect'

class MathProtectTest < Minitest::Test
  def test_display_math_inside_an_ordered_list
    markdown = <<~'MARKDOWN'
      1. 前向传播

          $$
          p_{i,t} = \pi(o_{i,t}\mid q,o_{i,<t})
          $$

          后续计算
    MARKDOWN

    paragraphs = render(markdown).css('ol > li > p').map { |p| p.text.split.join(' ') }

    assert_equal ['前向传播', '$$ p_{i,t} = \pi(o_{i,t}\mid q,o_{i,<t}) $$', '后续计算'], paragraphs
  end

  def test_inline_math_with_pipes_and_html_characters_in_a_table
    formula = '$x<y,\ |a|>0,\ \text{\&copy;}$'
    markdown = <<~MARKDOWN
      | 公式 | 说明 |
      | --- | --- |
      | #{formula} | 比较 |
    MARKDOWN

    assert_equal [formula, '比较'], render(markdown).css('tbody td').map(&:text)
  end

  private

  def render(markdown)
    config = Jekyll.configuration('quiet' => true, 'config' => File.expand_path('../_config.yml', __dir__))
    converter = Jekyll::Converters::Markdown.new(config)
    html = converter.convert(MathProtect.pre_process(markdown))
    Nokogiri::HTML.fragment(MathProtect.post_process(html))
  end
end
