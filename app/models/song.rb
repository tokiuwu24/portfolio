class Song < ApplicationRecord
  has_many :song_tags, dependent: :destroy
  has_many :tags, through: :song_tags
  has_many :favorites, dependent: :destroy

  validates :title, presence: true
  validates :artist, presence: true
  validates :release_year, presence: true
end