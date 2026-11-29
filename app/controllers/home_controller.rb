
class HomeController < ApplicationController
  def top
    @songs = Song.where(release_year: 2015..)
                 .includes(:tags)
                 .order(:release_year, :artist)
  end
end
