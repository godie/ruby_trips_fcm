#lib/segment.rb
require 'date'

class Segment
  # Constants for segment types
  MODE_HOTEL = "Hotel"
  MODE_FLIGHT = "Flight"
  MODE_TRAIN = "Train"
  
  # Static segment types (don't move)
  STATIC_MODES = [MODE_HOTEL].freeze
  
  # Transport segment types
  TRANSPORT_MODES = [MODE_FLIGHT, MODE_TRAIN].freeze

  attr_reader :mode, :origin, :destination, :start_time, :end_time, :raw

  def initialize(mode:, origin:, destination:, start_time:, end_time:, raw:)
    @mode         = mode
    @origin       = origin
    @destination  = destination
    @start_time   = start_time
    @end_time     = end_time
    @raw          = raw
  end

  def is_transport?
    TRANSPORT_MODES.include?(@mode)
  end

  def is_static?
    STATIC_MODES.include?(@mode)
  end

  def is_hotel?
    @mode == MODE_HOTEL
  end

  def is_flight?
    @mode == MODE_FLIGHT
  end

  def has_connection_with?(other)
    # By default, only flights have connections
    return false unless is_flight? && other.is_flight?
    
    # Must chain airports: arrive at X, depart from X
    return false unless destination == other.origin
    
    # Time difference between arrival and next departure less than 24 hours
    hours_diff = ((other.start_time - end_time) * 24).to_f
    hours_diff >= 0 && hours_diff < 24
  end

    def self.parse(line)
        raise ArgumentError, "line cannot be nil" if line.nil?

        stripped = line.strip
        unless stripped.start_with?("SEGMENT:")
        raise ArgumentError, "line must start with 'SEGMENT:'"
        end

        body = stripped.sub("SEGMENT:", "").strip

        # Extensible parsing: easy to add new types
        # Can be extended by adding new parse_* methods and conditions here
        if body.start_with?(MODE_HOTEL)
          parse_hotel(body, line)
        elsif body.start_with?(MODE_FLIGHT) || body.start_with?(MODE_TRAIN)
          parse_transport(body, line)
        else
          # Try to parse as generic transport (extensible for new types)
          parse_transport(body, line)
        end
    end


    private 
    # Example:
    # "Flight SVQ 2023-03-02 06:40 -> BCN 09:10"
    def self.parse_transport(body, line)
         # ["Flight", "SVQ", "2023-03-02", "06:40", "->", "BCN", "09:10"]
         parts = body.split

        # if not 7 parts and no arrow, error
        if parts.length < 7 || parts[4] != "->"
            raise ArgumentError, "cannot parse transport segment: #{line.inspect}"
        end

        mode        = parts[0]         # Flight / Train
        origin      = parts[1]         # SVQ
        date        = parts[2]         # 2023-03-02
        start_time  = parts[3]         # 06:40
        destination = parts[5]         # BCN
        end_time    = parts[6]         # 09:10
        
        start_dt = DateTime.parse("#{date} #{start_time}")
        end_dt   = DateTime.parse("#{date} #{end_time}")

        new(
            mode: mode,
            origin: origin,
            destination: destination,
            start_time: start_dt,
            end_time: end_dt,
            raw: line
        )

    end
    # Example:
    # "Hotel BCN 2023-01-05 -> 2023-01-10"
    def self.parse_hotel(body, line)
        # Remove the "Hotel" prefix
        rest = body.sub("Hotel", "").strip
        
        # Convert to array with split ["BCN", "2023-01-05", "->", "2023-01-10"]
        parts = rest.split

        # if not 4 strings and no arrow, error
        if parts.length != 4 || parts[2] != "->"
            raise ArgumentError, "cannot parse hotel segment: #{line.inspect}"
        end

        location    = parts[0]      # BCN
        start_date  = parts[1]      # 2023-01-05
        end_date    = parts[3]      # 2023-01-10

        new(
            mode: MODE_HOTEL,
            origin: location,
            destination: location,
            start_time: DateTime.parse("#{start_date} 00:00"),
            end_time: DateTime.parse("#{end_date} 00:00"),
            raw: line
        )
    end
end