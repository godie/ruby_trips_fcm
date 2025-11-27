# spec/trip_formatter_spec.rb
require_relative "../lib/segment"
require_relative "../lib/trip"
require_relative "../lib/trip_formatter"

RSpec.describe TripFormatter do
  let(:formatter) { described_class.new }

  describe "#format_segment" do
    context "when it's a hotel" do
      let(:hotel_segment) do
        Segment.parse("SEGMENT: Hotel BCN 2023-01-05 -> 2023-01-10")
      end

      it "formats a hotel correctly" do
        result = formatter.format_segment(hotel_segment)
        expect(result).to eq("Hotel at BCN on 2023-01-05 to 2023-01-10")
      end

      it "uses only the date without time for hotels" do
        result = formatter.format_segment(hotel_segment)
        expect(result).not_to include("00:00")
        expect(result).to match(/2023-01-05/)
      end
    end

    context "when it's a flight" do
      let(:flight_segment) do
        Segment.parse("SEGMENT: Flight SVQ 2023-03-02 06:40 -> BCN 09:10")
      end

      it "formats a flight correctly" do
        result = formatter.format_segment(flight_segment)
        expect(result).to eq("Flight from SVQ to BCN at 2023-03-02 06:40 to 09:10")
      end

      it "includes date and time for start, only time for end" do
        result = formatter.format_segment(flight_segment)
        expect(result).to include("2023-03-02 06:40")
        expect(result).to include("09:10")
        expect(result).not_to include("2023-03-02 09:10")
      end
    end

    context "when it's a train" do
      let(:train_segment) do
        Segment.parse("SEGMENT: Train SVQ 2023-02-15 09:30 -> MAD 11:00")
      end

      it "formats a train correctly" do
        result = formatter.format_segment(train_segment)
        expect(result).to eq("Train from SVQ to MAD at 2023-02-15 09:30 to 11:00")
      end
    end
  end

  describe "#format_trip" do
    let(:base) { "SVQ" }
    let(:segments) do
      [
        Segment.parse("SEGMENT: Flight SVQ 2023-01-05 20:40 -> BCN 22:10"),
        Segment.parse("SEGMENT: Hotel BCN 2023-01-05 -> 2023-01-10"),
        Segment.parse("SEGMENT: Flight BCN 2023-01-10 10:30 -> SVQ 11:50")
      ]
    end
    let(:trip) do
      Trip.new(
        base: base,
        segments: segments,
        main_destination: "BCN"
      )
    end

    it "includes the trip title" do
      result = formatter.format_trip(trip)
      expect(result).to start_with("TRIP to BCN")
    end

    it "formats all segments of the trip" do
      result = formatter.format_trip(trip)
      expect(result).to include("Flight from SVQ to BCN")
      expect(result).to include("Hotel at BCN")
      expect(result).to include("Flight from BCN to SVQ")
    end

    it "maintains the order of segments" do
      result = formatter.format_trip(trip)
      lines = result.split("\n")
      
      # The title is the first line
      expect(lines[0]).to eq("TRIP to BCN")
      
      # Verify that segments are in order
      flight_index = lines.index { |l| l.include?("Flight from SVQ to BCN") }
      hotel_index = lines.index { |l| l.include?("Hotel at BCN") }
      return_flight_index = lines.index { |l| l.include?("Flight from BCN to SVQ") }
      
      expect(flight_index).to be < hotel_index
      expect(hotel_index).to be < return_flight_index
    end

    it "uses line breaks to separate segments" do
      result = formatter.format_trip(trip)
      lines = result.split("\n")
      expect(lines.length).to eq(4) # title + 3 segments
    end

    context "with a trip without hotels" do
      let(:segments_without_hotel) do
        [
          Segment.parse("SEGMENT: Flight SVQ 2023-03-02 06:40 -> BCN 09:10"),
          Segment.parse("SEGMENT: Flight BCN 2023-03-02 15:00 -> NYC 22:45")
        ]
      end
      let(:trip_without_hotel) do
        Trip.new(
          base: base,
          segments: segments_without_hotel,
          main_destination: "NYC"
        )
      end

      it "formats only transport segments correctly" do
        result = formatter.format_trip(trip_without_hotel)
        expect(result).to start_with("TRIP to NYC")
        expect(result).to include("Flight from SVQ to BCN")
        expect(result).to include("Flight from BCN to NYC")
        expect(result).not_to include("Hotel")
      end
    end

    context "with a trip with a single segment" do
      let(:single_segment) do
        [
          Segment.parse("SEGMENT: Flight SVQ 2023-03-02 06:40 -> BCN 09:10")
        ]
      end
      let(:single_segment_trip) do
        Trip.new(
          base: base,
          segments: single_segment,
          main_destination: "BCN"
        )
      end

      it "formats a trip with a single segment correctly" do
        result = formatter.format_trip(single_segment_trip)
        lines = result.split("\n")
        expect(lines.length).to eq(2) # title + 1 segment
        expect(lines[0]).to eq("TRIP to BCN")
        expect(lines[1]).to include("Flight from SVQ to BCN")
      end
    end
  end

  describe "date and time formatting" do
    context "with dates in different months" do
      let(:segment) do
        Segment.parse("SEGMENT: Flight SVQ 2023-12-31 23:00 -> BCN 01:00")
      end

      it "handles month change correctly" do
        result = formatter.format_segment(segment)
        expect(result).to include("2023-12-31 23:00")
      end
    end

    context "with hotel crossing months" do
      let(:hotel) do
        Segment.parse("SEGMENT: Hotel BCN 2023-01-28 -> 2023-02-05")
      end

      it "formats hotel dates correctly" do
        result = formatter.format_segment(hotel)
        expect(result).to eq("Hotel at BCN on 2023-01-28 to 2023-02-05")
      end
    end
  end
end

