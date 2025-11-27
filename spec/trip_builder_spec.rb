# spec/trip_builder_spec.rb
require "stringio"
require "date"
require_relative "../lib/segment"
require_relative "../main"
require_relative "../lib/trip_builder"

RSpec.describe TripBuilder do
  let(:base) { "SVQ" }

  let(:input_text) do
    <<~TXT
      RESERVATION
      SEGMENT: Flight SVQ 2023-03-02 06:40 -> BCN 09:10

      RESERVATION
      SEGMENT: Hotel BCN 2023-01-05 -> 2023-01-10

      RESERVATION
      SEGMENT: Flight SVQ 2023-01-05 20:40 -> BCN 22:10
      SEGMENT: Flight BCN 2023-01-10 10:30 -> SVQ 11:50

      RESERVATION
      SEGMENT: Train SVQ 2023-02-15 09:30 -> MAD 11:00
      SEGMENT: Train MAD 2023-02-17 17:00 -> SVQ 19:30

      RESERVATION
      SEGMENT: Hotel MAD 2023-02-15 -> 2023-02-17

      RESERVATION
      SEGMENT: Flight BCN 2023-03-02 15:00 -> NYC 22:45
    TXT
  end

  it "groups segments into trips based on the base" do
    io = StringIO.new(input_text)
    segments = load_segments(io)

    builder = TripBuilder.new(base: base, segments: segments)
    trips = builder.build_trips

    expect(trips.size).to eq(3)

    destinations = trips.map(&:main_destination)
    expect(destinations).to eq(%w[BCN MAD NYC])

    sizes = trips.map { |t| t.segments.size }
    expect(sizes).to eq([3, 3, 2])
  end
end
