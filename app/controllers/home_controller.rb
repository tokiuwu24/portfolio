
class HomeController < ApplicationController
  allow_unauthenticated_access

  def top
  end

  def guest
    @songs = Song.where(release_year: 2015..)
                 .includes(:tags)
                 .order(:release_year, :artist)
  end
end