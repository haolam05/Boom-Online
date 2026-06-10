require_relative 'assets'

class Sound
    # backgronud song
    def background
        Assets.song("./audio/background_music.mp3")
    end

    # mouse click sample
    def mouse_click
        Assets.sample("./audio/mouse_click.mp3")
    end

    # game start sample
    def game_start
        Assets.sample("./audio/game_start.mp3")
    end

    # game over sample
    def game_over
        Assets.sample("./audio/game_over.mp3")
    end

    # plant boom sample
    def plant_boom
        Assets.sample("./audio/plant_boom.wav")
    end

    # boom explode sample
    def boom_explode
        Assets.sample("./audio/boom_explode.mp3")
    end
end
