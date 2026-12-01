class Item < ApplicationRecord
  has_one_attached :photo

  belongs_to :donation, optional: true
  belongs_to :user

  has_many :category_items, dependent: :destroy
  has_many :categories, through: :category_items

  validates :name, :categories, presence: true
end
