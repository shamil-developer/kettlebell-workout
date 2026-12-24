class KettlebellWorkout < Formula
  desc "Plan and run single-kettlebell workouts on macOS"
  homepage "https://github.com/shamil-developer/kettlebell-workout"
  url "https://github.com/shamil-developer/kettlebell-workout/releases/download/v0.1.2/kettlebell-workout-0.1.2-macos-arm64.tar.gz"
  version "0.1.2"
  sha256 "bf801adf2e5f8e3a73b75db86562f811d9eb484f9daf9dbb160a135fda2f6f88"
  license "MIT"

  depends_on arch: :arm64
  depends_on macos: :golden_gate

  def install
    if File.directory?("Kettlebell Workout.app")
      libexec.install "Kettlebell Workout.app"
    else
      # Homebrew may unwrap the archive's single top-level app directory.
      (libexec/"Kettlebell Workout.app").install "Contents"
    end
    app = opt_libexec/"Kettlebell Workout.app"
    (bin/"kettlebell-workout").write <<~SH
      #!/bin/sh
      exec /usr/bin/open "#{app}"
    SH
    chmod 0o755, bin/"kettlebell-workout"
  end

  def caveats
    <<~EOS
      Start Kettlebell Workout with:
        kettlebell-workout
    EOS
  end

  test do
    app = libexec/"Kettlebell Workout.app"
    system "/usr/bin/codesign", "--verify", "--strict", app
    assert_equal "dev.shamil.kettlebell-workout",
      shell_output("/usr/bin/plutil -extract CFBundleIdentifier raw '#{app}/Contents/Info.plist'").strip
    assert_equal "27.0",
      shell_output("/usr/bin/plutil -extract LSMinimumSystemVersion raw '#{app}/Contents/Info.plist'").strip
    assert_equal "AppIcon.icns",
      shell_output("/usr/bin/plutil -extract CFBundleIconFile raw '#{app}/Contents/Info.plist'").strip
    assert_predicate app/"Contents/Resources/AppIcon.icns", :exist?
    assert_predicate app/"Contents/MacOS/KettlebellWorkout", :executable?
  end
end
