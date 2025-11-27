# main.rb
require_relative "lib/segment"
require_relative "lib/trip_builder"
require_relative "lib/trip_formatter"

def load_segments(file)
    segments = []
    file.each_line do |line|
        trimed = line.strip
        next if trimed == "" # is empty line skip it

        if trimed.start_with?("SEGMENT:")
            segment = Segment.parse(trimed)
            segments << segment
        end
    end
    segments
end

if $PROGRAM_NAME == __FILE__
    based = ENV.fetch("BASED") do
    warn "ERROR: BASED env var is required (e.g. BASED=SVQ)"
    exit 1
  end

  file_path = ARGV[0]
  unless file_path
    warn "Usage: BASED=SVQ bundle exec ruby main.rb input.txt"
    exit 1
  end

  segments=nil
  File.open(file_path, "r") do |file|
    segments = load_segments(file)
    trip_builder = TripBuilder.new(base: based, segments: segments)
    trips = trip_builder.build_trips
    formatter = TripFormatter.new
    
    trips.each do |trip|
      puts formatter.format_trip(trip)
      puts
    end
  end

end
    