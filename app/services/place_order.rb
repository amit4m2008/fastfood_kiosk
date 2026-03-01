class PlaceOrder
  MENU_ITEMS = [
    { item_id: 1, name: "Cheeseburger", price_cents: 899, prep_seconds: 90 },
    { item_id: 2, name: "Fries",        price_cents: 399, prep_seconds: 60 },
    { item_id: 3, name: "Milkshake",    price_cents: 499, prep_seconds: 75 },
    { item_id: 4, name: "Salad",        price_cents: 699, prep_seconds: 45 },
    { item_id: 5, name: "Nuggets",      price_cents: 599, prep_seconds: 80 }
  ].freeze

  STATION_COUNT = 2

  def initialize(items)
    @items = items
  end

  def call
    return if has_validation_errors?

    subtotal_cents = calculate_subtotal
    discount_cents = calculate_discount(subtotal_cents)
    total_cents = subtotal_cents - discount_cents
    prep_details = calculate_estimated_prep_details

    {
      subtotal_cents: subtotal_cents,
      discount_cents: discount_cents,
      total_cents: total_cents,
      estimated_prep_seconds: prep_details[:estimated_prep_seconds],
      prep_schedule: prep_details[:prep_schedule]
    }
  end

  private

  def has_validation_errors?
    @items.blank? || has_invalid_quantity? || !all_items_present?
  end

  def has_invalid_quantity?
    @items.any? { |item| item[:qty].to_i <= 0 }
  end

  def all_items_present?
    @items.all? { |item| find_menu_item(item[:item_id]) }
  end

  def find_menu_item(item_id)
    MENU_ITEMS.find { |menu_item| menu_item[:item_id] == item_id.to_i }
  end

  def calculate_subtotal
    @items.sum do |item|
      menu_item = find_menu_item(item[:item_id])
      next 0 unless menu_item
      menu_item[:price_cents] * item[:qty].to_i
    end
  end

  def calculate_discount(subtotal_cents)
    subtotal_cents >= 2000 ? (subtotal_cents * 0.1).round : 0
  end

  def calculate_estimated_prep_seconds
    @items.map do |item|
      menu_item = find_menu_item(item[:item_id])
      next 0 unless menu_item
      menu_item[:prep_seconds] * item[:qty].to_i
    end.max || 0
  end

  def calculate_estimated_prep_details
    station_loads = Array.new(STATION_COUNT, 0)

    @items.each do |item|
      menu_item = find_menu_item(item[:item_id])
      next unless menu_item

      line_prep = menu_item[:prep_seconds] * item[:qty].to_i

      # Find least loaded station
      least_loaded_index = station_loads.each_with_index.min_by { |load, _| load }[1]
      station_loads[least_loaded_index] += line_prep
    end

    # Sort the stations in descending order of load
    prep_schedule = station_loads
                      .each_with_index
                      .map { |load, index| [index + 1, load] }
                      .sort_by { |(_, load)| -load }

    {
      estimated_prep_seconds: station_loads.max,
      prep_schedule: prep_schedule
    }
  end
end
