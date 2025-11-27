# spec/trip_spec.rb
require_relative "../lib/segment"
require_relative "../lib/trip"

RSpec.describe Trip do
  let(:base) { "SVQ" }

  describe "#flight_connections" do
    context "when trip has flight connections" do
      let(:segments) do
        [
          Segment.parse("SEGMENT: Flight SVQ 2023-03-02 06:40 -> BCN 09:10"),
          Segment.parse("SEGMENT: Flight BCN 2023-03-02 15:00 -> NYC 22:45")
        ]
      end
      let(:trip) do
        Trip.new(
          base: base,
          segments: segments,
          main_destination: "NYC"
        )
      end

      it "detects a connection between consecutive flights" do
        connections = trip.flight_connections
        expect(connections.length).to eq(1)
        expect(connections.first.length).to eq(2)
      end

      it "returns the correct connected segments" do
        connections = trip.flight_connections
        first_segment = connections.first[0]
        second_segment = connections.first[1]

        expect(first_segment.destination).to eq("BCN")
        expect(second_segment.origin).to eq("BCN")
      end
    end

    context "when trip has multiple flight connections" do
      let(:segments) do
        [
          Segment.parse("SEGMENT: Flight SVQ 2023-03-02 06:40 -> BCN 09:10"),
          Segment.parse("SEGMENT: Flight BCN 2023-03-02 15:00 -> MAD 16:30"),
          Segment.parse("SEGMENT: Flight MAD 2023-03-02 18:00 -> NYC 22:45")
        ]
      end
      let(:trip) do
        Trip.new(
          base: base,
          segments: segments,
          main_destination: "NYC"
        )
      end

      it "detects all connections in the trip" do
        connections = trip.flight_connections
        expect(connections.length).to eq(2)
      end

      it "returns connections in order" do
        connections = trip.flight_connections
        first_connection = connections[0]
        second_connection = connections[1]

        expect(first_connection[0].origin).to eq("SVQ")
        expect(first_connection[1].destination).to eq("MAD")
        expect(second_connection[0].origin).to eq("BCN")
        expect(second_connection[1].destination).to eq("NYC")
      end
    end

    context "when trip has no flight connections" do
      let(:segments) do
        [
          Segment.parse("SEGMENT: Flight SVQ 2023-03-02 06:40 -> BCN 09:10"),
          Segment.parse("SEGMENT: Hotel BCN 2023-03-02 -> 2023-03-05"),
          Segment.parse("SEGMENT: Flight BCN 2023-03-05 10:00 -> SVQ 11:30")
        ]
      end
      let(:trip) do
        Trip.new(
          base: base,
          segments: segments,
          main_destination: "BCN"
        )
      end

      it "returns empty array when there are no connections" do
        connections = trip.flight_connections
        expect(connections).to be_empty
      end
    end

    context "when trip has flights but wait time exceeds 24 hours" do
      let(:segments) do
        [
          Segment.parse("SEGMENT: Flight SVQ 2023-03-02 06:40 -> BCN 09:10"),
          Segment.parse("SEGMENT: Flight BCN 2023-03-04 15:00 -> NYC 22:45")
        ]
      end
      let(:trip) do
        Trip.new(
          base: base,
          segments: segments,
          main_destination: "NYC"
        )
      end

      it "does not detect connection when wait time is more than 24 hours" do
        connections = trip.flight_connections
        expect(connections).to be_empty
      end
    end

    context "when trip has trains instead of flights" do
      let(:segments) do
        [
          Segment.parse("SEGMENT: Train SVQ 2023-03-02 06:40 -> BCN 09:10"),
          Segment.parse("SEGMENT: Train BCN 2023-03-02 15:00 -> MAD 16:30")
        ]
      end
      let(:trip) do
        Trip.new(
          base: base,
          segments: segments,
          main_destination: "MAD"
        )
      end

      it "does not detect connections for trains" do
        connections = trip.flight_connections
        expect(connections).to be_empty
      end
    end

    context "when trip has mixed flights and trains" do
      let(:segments) do
        [
          Segment.parse("SEGMENT: Flight SVQ 2023-03-02 06:40 -> BCN 09:10"),
          Segment.parse("SEGMENT: Train BCN 2023-03-02 15:00 -> MAD 16:30"),
          Segment.parse("SEGMENT: Flight MAD 2023-03-02 18:00 -> NYC 22:45")
        ]
      end
      let(:trip) do
        Trip.new(
          base: base,
          segments: segments,
          main_destination: "NYC"
        )
      end

      it "only detects connections between flights, not trains" do
        connections = trip.flight_connections
        # Only the connection between the two flights should be detected
        # (if they were consecutive, but here there's a train in between)
        expect(connections.length).to eq(0)
      end
    end

    context "when trip has a single segment" do
      let(:segments) do
        [
          Segment.parse("SEGMENT: Flight SVQ 2023-03-02 06:40 -> BCN 09:10")
        ]
      end
      let(:trip) do
        Trip.new(
          base: base,
          segments: segments,
          main_destination: "BCN"
        )
      end

      it "returns empty array for single segment" do
        connections = trip.flight_connections
        expect(connections).to be_empty
      end
    end
  end
end

