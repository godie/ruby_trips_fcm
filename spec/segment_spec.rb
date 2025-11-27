# spec/segment_spec.rb
require_relative "../lib/segment"

RSpec.describe Segment do
  describe ".parse" do
    context "when it's a flight" do
      let(:line) { "SEGMENT: Flight SVQ 2023-03-02 06:40 -> BCN 09:10" }
      let(:segment) { described_class.parse(line) }

      it "parses the mode correctly" do
        expect(segment.mode).to eq("Flight")
      end

      it "parses origin and destination" do
        expect(segment.origin).to eq("SVQ")
        expect(segment.destination).to eq("BCN")
      end

      it "parses dates and times" do
        expect(segment.start_time).to eq(DateTime.new(2023, 3, 2, 6, 40))
        expect(segment.end_time).to eq(DateTime.new(2023, 3, 2, 9, 10))
      end
    end

    context "when it's a train" do
      let(:line) { "SEGMENT: Train MAD 2023-02-17 17:00 -> SVQ 19:30" }
      let(:segment) { described_class.parse(line) }

      it "parses the mode as Train" do
        expect(segment.mode).to eq("Train")
      end

      it "parses origin and destination" do
        expect(segment.origin).to eq("MAD")
        expect(segment.destination).to eq("SVQ")
      end
    end

    context "when it's a hotel" do
      let(:line) { "SEGMENT: Hotel BCN 2023-01-05 -> 2023-01-10" }
      let(:segment) { described_class.parse(line) }

      it "uses mode = Hotel" do
        expect(segment.mode).to eq("Hotel")
      end

      it "uses the city as both origin and destination" do
        expect(segment.origin).to eq("BCN")
        expect(segment.destination).to eq("BCN")
      end

      it "parses start and end dates" do
        expect(segment.start_time).to eq(DateTime.new(2023, 1, 5, 0, 0))
        expect(segment.end_time).to eq(DateTime.new(2023, 1, 10, 0, 0))
      end
    end

    context "when the line doesn't start with SEGMENT" do
      it "raises an error" do
        expect {
          described_class.parse("RESERVATION")
        }.to raise_error(ArgumentError)
      end
    end
  end

  describe "#has_connection_with?" do
    context "when both segments are flights" do
      context "with valid connection (less than 24 hours)" do
        it "returns true when there's a connection of less than 24 hours" do
          s1 = Segment.parse("SEGMENT: Flight SVQ 2023-03-02 06:40 -> BCN 09:10")
          s2 = Segment.parse("SEGMENT: Flight BCN 2023-03-02 15:00 -> NYC 22:45")

          expect(s1.has_connection_with?(s2)).to be true
        end

        it "returns true when connection is exactly 0 hours (same time)" do
          s1 = Segment.parse("SEGMENT: Flight SVQ 2023-03-02 06:40 -> BCN 09:10")
          s2 = Segment.parse("SEGMENT: Flight BCN 2023-03-02 09:10 -> NYC 12:00")

          expect(s1.has_connection_with?(s2)).to be true
        end

        it "returns true when connection is just under 24 hours" do
          s1 = Segment.parse("SEGMENT: Flight SVQ 2023-03-02 06:40 -> BCN 09:10")
          s2 = Segment.parse("SEGMENT: Flight BCN 2023-03-03 09:09 -> NYC 12:00")

          expect(s1.has_connection_with?(s2)).to be true
        end

        it "returns true when connection spans midnight" do
          s1 = Segment.parse("SEGMENT: Flight SVQ 2023-03-02 20:00 -> BCN 22:00")
          s2 = Segment.parse("SEGMENT: Flight BCN 2023-03-03 10:00 -> NYC 15:00")

          expect(s1.has_connection_with?(s2)).to be true
        end
      end

      context "with invalid connection (24 hours or more)" do
        it "returns false when the wait time is exactly 24 hours" do
          s1 = Segment.parse("SEGMENT: Flight SVQ 2023-03-02 06:40 -> BCN 09:10")
          s2 = Segment.parse("SEGMENT: Flight BCN 2023-03-03 09:10 -> NYC 12:00")

          expect(s1.has_connection_with?(s2)).to be false
        end

        it "returns false when the wait time is greater than 24 hours" do
          s1 = Segment.parse("SEGMENT: Flight SVQ 2023-03-01 06:40 -> BCN 09:10")
          s2 = Segment.parse("SEGMENT: Flight BCN 2023-03-03 15:00 -> NYC 22:45")

          expect(s1.has_connection_with?(s2)).to be false
        end
      end

      context "when airports don't chain" do
        it "returns false when destination doesn't match next origin" do
          s1 = Segment.parse("SEGMENT: Flight SVQ 2023-03-02 06:40 -> BCN 09:10")
          s2 = Segment.parse("SEGMENT: Flight MAD 2023-03-02 15:00 -> NYC 22:45")

          expect(s1.has_connection_with?(s2)).to be false
        end

        it "returns false when segments are in wrong order" do
          s1 = Segment.parse("SEGMENT: Flight SVQ 2023-03-02 06:40 -> BCN 09:10")
          s2 = Segment.parse("SEGMENT: Flight BCN 2023-03-01 15:00 -> NYC 22:45")

          expect(s1.has_connection_with?(s2)).to be false
        end
      end
    end

    context "when segments are not both flights" do
      it "returns false when first segment is a train" do
        s1 = Segment.parse("SEGMENT: Train SVQ 2023-03-02 06:40 -> BCN 09:10")
        s2 = Segment.parse("SEGMENT: Flight BCN 2023-03-02 15:00 -> NYC 22:45")

        expect(s1.has_connection_with?(s2)).to be false
      end

      it "returns false when second segment is a train" do
        s1 = Segment.parse("SEGMENT: Flight SVQ 2023-03-02 06:40 -> BCN 09:10")
        s2 = Segment.parse("SEGMENT: Train BCN 2023-03-02 15:00 -> NYC 22:45")

        expect(s1.has_connection_with?(s2)).to be false
      end

      it "returns false when both are trains" do
        s1 = Segment.parse("SEGMENT: Train SVQ 2023-03-02 06:40 -> BCN 09:10")
        s2 = Segment.parse("SEGMENT: Train BCN 2023-03-02 15:00 -> NYC 22:45")

        expect(s1.has_connection_with?(s2)).to be false
      end

      it "returns false when one is a hotel" do
        s1 = Segment.parse("SEGMENT: Flight SVQ 2023-03-02 06:40 -> BCN 09:10")
        s2 = Segment.parse("SEGMENT: Hotel BCN 2023-03-02 -> 2023-03-05")

        expect(s1.has_connection_with?(s2)).to be false
      end
    end
  end

end
