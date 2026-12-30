require "minitest/autorun"
require "open3"
require "uri"
require "tmpdir"
require "fileutils"

class VikingUrlTest < Minitest::Test
  SCRIPT = File.expand_path("viking-url.rb", __dir__)

  def render(value)
    output, error, status = Open3.capture3("/usr/bin/ruby", SCRIPT, "--print-url", value)
    assert status.success?, error
    output.strip
  end

  def test_joeys_studio_example
    assert_equal "https://memories.stout.zone/studio/filesystem?upload=false&uri=viking%3A%2F%2Fuser%2Fjoey%2Fresources%2Fknowledge-base%2Freferences%2F&file=viking%3A%2F%2Fuser%2Fjoey%2Fresources%2Fknowledge-base%2Freferences%2Fphilosophies-for-every-session.md",
                 render("viking://~/resources/knowledge-base/references/philosophies-for-every-session.md")
  end

  def test_full_uri_and_special_characters
    query = URI.decode_www_form(URI(render("viking://user/joey/resources/a b/魚 & #?.md")).query).to_h
    assert_equal "viking://user/joey/resources/a b/", query.fetch("uri")
    assert_equal "viking://user/joey/resources/a b/魚 & #?.md", query.fetch("file")
  end

  def test_escaped_path_is_decoded_once
    query = URI.decode_www_form(URI(render("viking://user/joey/resources/a%20b/100%25.md")).query).to_h
    assert_equal "viking://user/joey/resources/a b/", query.fetch("uri")
    assert_equal "viking://user/joey/resources/a b/100%.md", query.fetch("file")
  end

  def test_directory_preserves_trailing_slash
    query = URI.decode_www_form(URI(render("viking://resources/shared/")).query).to_h
    assert_equal "viking://resources/shared/", query.fetch("uri")
    assert_equal "viking://resources/shared/", query.fetch("file")
  end

  def test_other_schemes_fail
    output, _, status = Open3.capture3("/usr/bin/ruby", SCRIPT, "--print-url", "https://example.com")
    refute status.success?
    assert_empty output
  end

  def test_installer_preserves_symlinks
    Dir.mktmpdir("viking-handler-test") do |home|
      FileUtils.mkdir_p(File.join(home, "Applications"))
      app = File.join(home, "Applications/Viking Studio.app")
      File.symlink("/Applications", app)
      _, error, status = Open3.capture3({ "HOME" => home }, "/bin/bash", File.expand_path("viking-handler.sh", __dir__))
      refute status.success?
      assert_match "Refusing to replace a symlink", error
      assert File.symlink?(app)
    end
  end

  def test_installer_preserves_unrelated_apps
    Dir.mktmpdir("viking-handler-test") do |home|
      contents = File.join(home, "Applications/Viking Studio.app/Contents")
      FileUtils.mkdir_p(contents)
      plist = File.join(contents, "Info.plist")
      File.write(plist, '<plist version="1.0"><dict><key>CFBundleIdentifier</key><string>example.unrelated</string></dict></plist>')
      _, error, status = Open3.capture3({ "HOME" => home }, "/bin/bash", File.expand_path("viking-handler.sh", __dir__))
      refute status.success?
      assert_match "Refusing to replace an unrelated application", error
      assert File.exist?(plist)
    end
  end
end
