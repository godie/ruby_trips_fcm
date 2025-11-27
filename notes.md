# Implementation
I tried to implement all the points from the README.

The implementation is in the `lib` folder. I created the following files:

## segment.rb
- The responsibility of this class is to read the lines and parse the segments. I identified 2 types of segments: `static` and `transport`. Static means segments that don't move from a place to another (like hotels), transport is like flights or trains. There are 2 constants defined to identify them.
- I was thinking about adding a base class `segment_parser` that extends to `hotel_parser` and `transport_parser`, but I didn't implement it because I think it's over-engineering and follows the principle "maybe you don't need it". See `future_work.md` for a proposed Strategy + Registry pattern.

## trip.rb
- The responsibility of `Trip` class is to store all the trip data and the segments involved in each trip. It can also check for existing connections with flights.

## trip_builder.rb
- The `TripBuilder` class contains the logic to order and group the segments. Once the parsing is successful, the `TripBuilder` takes the segments, orders them by date from minor to higher, and builds all trips found in the input file.
- It also separates or merges the segments into static and transport, and verifies if a static segment exists inside a trip. I have a diagram for the logic: [trips-flow.png](trips-flow.png) 
- **Note** the image is in spanglish.

## trip_formatter.rb
- The `TripFormatter` class receives the trips and shows the output for each trip. We could extend this class to show the output in other formats like JSON, HTML, etc.

## main.rb
- The entry point of the application. It loads segments from the input file, uses `TripBuilder` to build trips, and `TripFormatter` to display them.

# Testing
I'm using the `rspec` gem to test the files. The test files are in the `spec` folder. You can run:

* First:
```ruby
bundle install 
```

* Then for all tests:
```
bundle exec rspec 
```

* For a specific spec:
```ruby
bundle exec rspec spec/trip_spec.rb
```
