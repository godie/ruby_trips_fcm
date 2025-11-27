# lib/trip.rb
class Trip
  attr_reader :base, :segments, :main_destination

  def initialize(base:, segments:, main_destination:)
    @base = base
    @segments = sort_segments_for_display(segments)
    @main_destination = main_destination
  end

  def title
    "TRIP to #{main_destination}"
  end

  def flight_connections
    connections = []

    ordered = segments.sort_by(&:start_time)

    ordered.each_cons(2) do |a, b|
      connections << [a, b] if a.has_connection_with?(b)
    end

    connections
  end

  private

  def sort_segments_for_display(segments)
    # Separate transport and static segments
    transport_segments = segments.select(&:is_transport?).sort_by(&:start_time)
    static_segments = segments.select(&:is_static?)
    
    result = []
    transport_segments.each do |transport|
      result << transport
      # Insert static segments that are at the destination of this transport
      # Static segments appear after the transport that arrives at that location
      static_segments.each do |static_segment|
        if static_segment.origin == transport.destination && 
           !result.include?(static_segment)
          # Static segment is shown after the transport that arrives
          result << static_segment
        end
      end
    end
    
    # Add any remaining static segments that haven't been inserted
    static_segments.each do |static_segment|
      result << static_segment unless result.include?(static_segment)
    end
    
    result
  end
end
