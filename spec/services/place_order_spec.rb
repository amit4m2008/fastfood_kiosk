require 'rails_helper'

RSpec.describe PlaceOrder do
  describe '#call' do
    subject(:result) { described_class.new(items).call }

    context 'with valid items and discount applied' do
      let(:items) do
        [
          { item_id: 1, qty: 2 },
          { item_id: 2, qty: 1 }
        ]
      end

      it 'calculates subtotal correctly' do
        expect(result[:subtotal_cents]).to eq(2197)
      end

      it 'applies 10% discount when subtotal >= 2000' do
        expect(result[:discount_cents]).to eq((2197 * 0.1).round)
      end

      it 'calculates total correctly' do
        expected_total = 2197 - (2197 * 0.1).round
        expect(result[:total_cents]).to eq(expected_total)
      end

      it 'returns estimated prep time using greedy scheduling' do
        expect(result[:estimated_prep_seconds]).to be > 0
      end

      it 'returns sorted prep schedule in descending order' do
        loads = result[:prep_schedule].map(&:last)
        expect(loads).to eq(loads.sort.reverse)
      end
    end

    context 'when subtotal is below discount threshold i.e. 2000' do
      let(:items) { [{ item_id: 2, qty: 1 }] }

      it 'does not apply discount' do
        expect(result[:discount_cents]).to be_zero
      end
    end

    context 'when item params is blank' do
      let(:items) { [] }

      it 'returns nil' do
        expect(result).to be_nil
      end
    end

    context 'when quantity is zero or negative' do
      let(:items) { [{ item_id: 1, qty: -1 }] }

      it 'returns nil' do
        expect(result).to be_nil
      end
    end

    context 'when item does not exist in menu' do
      let(:items) { [{ item_id: 999, qty: 1 }] }

      it 'returns nil' do
        expect(result).to be_nil
      end
    end

    context '2-station greedy behavior' do
      let(:items) do
        [
          { item_id: 1, qty: 2 },
          { item_id: 2, qty: 1 },
          { item_id: 3, qty: 1 }
        ]
      end

      it 'distributes load correctly and returns max load' do
        expect(result[:estimated_prep_seconds]).to eq(180)
      end

      it 'returns stations sorted by highest load first' do
        expect(result[:prep_schedule]).to eq([
          [1, 180],
          [2, 135]
        ])
      end
    end
  end
end
