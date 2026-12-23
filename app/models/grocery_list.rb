# A household's saved grocery list, generated from the planned meals between
# start_date and end_date (see GroceryListBuilder). It's a snapshot: later
# changes to the plan don't change it.
class GroceryList < ApplicationRecord
  belongs_to :household
  has_many :items, class_name: "GroceryListItem", dependent: :delete_all

  validates :name, length: {maximum: 60}
  validates :start_date, :end_date, presence: true

  # Sets several items' statuses, given as [{id:, status:}, ...], so a run of
  # check-offs can be saved together. If an item is given twice, the last
  # status wins. Items no longer on the list are skipped, so one of them can't
  # block the rest. Returns false, with errors and nothing changed, if a
  # status is unknown.
  def update_item_statuses(changes)
    statuses = changes.to_h { |change| [change[:id].to_s, change[:status]] }
    if (statuses.values - GroceryListItem.statuses.keys).any?
      errors.add(:items, "have an unknown status")
      return false
    end

    transaction do
      statuses.keys.group_by { |id| statuses[id] }.each do |status, ids|
        items.where(id: ids).update_all(status: status, updated_at: Time.current)
      end
    end
    true
  end
end
