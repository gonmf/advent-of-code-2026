input = File.read('02.input')

# problem 1

program = input.strip

waypoints = 'roygbvroygbvroygbvroygbvroygbvroygbvroygbvroygbv'
waypoints2 = "#{waypoints}#{waypoints}"

pos = waypoints.index('r')
distance = 0

program.chars.each do |c|
  idx = waypoints2.index(c, pos + 1)
  distance += idx - pos
  pos = idx % waypoints.size
end

puts distance

# problem 2

options = {}
program.chars.each do |c|
  options[c] = (options[c] || 0) + 1
end

cycles = program.size

pos = waypoints.index('r')
distance = 0

while cycles > 0
  available = options.keys.select { |k| options[k] > 0 }.map { |k| [k,  waypoints2.index(k, pos + 1)] }
  furthest_option = available.sort_by { |v| -v[1] }[0][0]

  idx = waypoints2.index(furthest_option, pos + 1)
  distance += idx - pos
  pos = idx % waypoints.size

  options[furthest_option] -= 1
  cycles -= 1
end

puts distance
