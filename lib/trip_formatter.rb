# lib/trip_formatter.rb
# Class responsible for formatting trips and segments
# Easy to extend for new formats (JSON, HTML, etc.)

class TripFormatter
  def format_trip(trip)
    lines = [trip.title]
    #connections = trip.flight_connections
    
    trip.segments.each do |segment|
      lines << format_segment(segment)
      
      # Check if this segment is part of a connection
      #connection = find_connection_for_segment(segment, connections)
      #if connection && connection[0] == segment
      #  lines << format_connection(connection)
      #end
    end
    
    lines.join("\n")
  end

  def format_segment(segment)
    if segment.is_hotel?
      format_hotel(segment)
    else
      format_transport(segment)
    end
  end

  private

  def find_connection_for_segment(segment, connections)
    connections.find { |conn| conn[0] == segment || conn[1] == segment }
  end

  def format_connection(connection)
    first_segment, second_segment = connection
    layover_time = calculate_layover_time(first_segment, second_segment)
    airport = first_segment.destination
    
    "Connection at #{airport} (layover #{layover_time})"
  end
  # this method name initialy was scale_time but escala for airport is layover lol
  def calculate_layover_time(first_segment, second_segment)
    total_minutes = ((second_segment.start_time - first_segment.end_time) * 24 * 60).to_i
    hours = total_minutes / 60
    minutes = total_minutes % 60
    
    if hours > 0 && minutes > 0
      "#{hours}h #{minutes}m"
    elsif hours > 0
      "#{hours}h"
    else
      "#{minutes}m"
    end
  end

  def format_hotel(segment)
    start_date = segment.start_time.strftime("%Y-%m-%d")
    end_date = segment.end_time.strftime("%Y-%m-%d")
    "Hotel at #{segment.origin} on #{start_date} to #{end_date}"
  end

  def format_transport(segment)
    start_datetime = segment.start_time.strftime("%Y-%m-%d %H:%M")
    end_time = segment.end_time.strftime("%H:%M")
    "#{segment.mode} from #{segment.origin} to #{segment.destination} at #{start_datetime} to #{end_time}"
  end
end

