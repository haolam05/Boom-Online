require 'gosu'

# Process-wide asset cache.
#
# Gosu images, samples and songs are immutable once loaded and are safe to share,
# so each file should be read from disk only once and then reused. The original
# code created a fresh Gosu::Image/Sample/Song on many code paths that run every
# frame (menus, the boss life counter, item effects, the pause button, ...), which
# re-decoded PNGs and re-read audio from disk 60 times a second. That is the single
# biggest cause of the game feeling slow, and it is dramatically worse inside a
# packaged executable because every read hits an antivirus-scanned temp folder.
#
# Routing those loads through Assets keeps exactly one object per file.
module Assets
  @images  = {}
  @samples = {}
  @songs   = {}

  # returns a cached, tileable Gosu::Image for the given path
  def self.image(path)
    @images[path] ||= Gosu::Image.new(path, :tileable => true)
  end

  # returns a cached Gosu::Sample for the given path
  def self.sample(path)
    @samples[path] ||= Gosu::Sample.new(path)
  end

  # returns a cached Gosu::Song for the given path
  def self.song(path)
    @songs[path] ||= Gosu::Song.new(path)
  end
end
