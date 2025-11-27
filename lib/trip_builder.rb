# lib/trip_builder.rb
require_relative "trip"

class TripBuilder
  def initialize(base:, segments:)
    @base = base
    @segments = segments
  end

  # Returns an array of Trip
  def build_trips
    # 1. Separate transport and static segments (hotels, etc.)
    # Using polymorphic methods to facilitate extension
    transport_segments = @segments.select(&:is_transport?)
    static_segments = @segments.select(&:is_static?)
    
    # 2. Sort transport segments by time
    sorted = transport_segments.sort_by { |segment| segment.start_time }

    trips = []

    current_segments = []
    inside_trip = false
    last_non_base_destination = nil

    sorted.each do |segment|
      if !inside_trip
        # Open a trip only when the user LEAVES the base
        #
        # Example: Flight SVQ -> BCN  => opens a new TRIP
        if segment.origin == @base && segment.destination != @base
          inside_trip = true
          current_segments << segment
          last_non_base_destination = segment.destination
        # If we arrive at the base without having left, ignore the segment
        # (it's just a return home, not part of a trip)
        elsif segment.destination == @base
          # Ignore segments that arrive at the base when we're not on a trip
          next
        else
          # Transport segment that doesn't leave or arrive at the base
          # This can happen with intermediate segments
          # We ignore them if we're not on a trip
          next
        end
      else
        # We're already inside a trip
        current_segments << segment

        # Keep track of the last city different from the base
        if segment.destination != @base
          last_non_base_destination = segment.destination
        end

        # If we return to the base, close the trip
        if segment.destination == @base
          # Add static segments before creating the Trip
          trip_with_static = add_static_segments(current_segments, static_segments)
          trips << Trip.new(
            base: @base,
            segments: trip_with_static,
            main_destination: last_non_base_destination
          )
          current_segments = []
          inside_trip = false
          last_non_base_destination = nil
        end
      end
    end

    # If we're still "on a trip" at the end (NYC case, no return home),
    # also close it as an open trip.
    if inside_trip && !current_segments.empty?
      # Add relevant static segments before creating the Trip
      trip_with_static = add_static_segments(current_segments, static_segments)
      trips << Trip.new(
        base: @base,
        segments: trip_with_static,
        main_destination: last_non_base_destination
      )
    end

    trips
  end

  private

  # Generic method to add static segments (hotels, etc.)
  # Easy to extend for new types of static segments
  def add_static_segments(transport_segments, static_segments)
    return transport_segments.dup if transport_segments.empty?

    trip_start = transport_segments.map(&:start_time).min
    trip_end = transport_segments.map(&:end_time).max
    trip_locations = transport_segments.flat_map { |s| [s.origin, s.destination] }.uniq - [@base]

    result = transport_segments.dup

    static_segments.each do |static_segment|
      # Include static segment if it's in a trip location and overlaps in time
      if trip_locations.include?(static_segment.origin) && static_segment.start_time <= trip_end && static_segment.end_time >= trip_start
        result << static_segment
      end
    end

    # Sort all segments by time
    result.sort_by(&:start_time)
  end
end
