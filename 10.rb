require 'set'

# problem 1

input = File.read('10.input')

lines = input.split("\n")

regions = []
region = []

lines.each do |line|
  if line == ''
    regions.push(region)
    region = []
    next
  end

  region.push(line)
end

if region.count > 0
  regions.push(region)
end

def calc_fewest_instructions_for_robot(region, visited, robot)
  to_visit = [[robot, 0]]
  fewest = nil

  while to_visit.count > 0
    pos, distance = to_visit.pop
    x, y = pos

    c = region.dig(y, x)
    next if c == '#'

    v = visited.dig(y, x)
    next if !v.nil? && v <= distance

    visited[y][x] = distance

    if c == 'S'
      fewest = distance
      next
    end

    to_visit.push([[x, y + 1], distance + 1])
    to_visit.push([[x, y - 1], distance + 1])
    to_visit.push([[x + 1, y], distance + 1])
    to_visit.push([[x - 1, y], distance + 1])
  end

  fewest
end

def calc_sum_of_fewest_instructions(region)
  region = region.map { |l| l.chars }

  robots = []

  visited = region.map.with_index { |l, y| l.map.with_index { |c, x| c == '@' ? robots.push([x, y]) && nil : nil } }

  robots.map { |robot| calc_fewest_instructions_for_robot(region, visited, robot) }.sum
end

total = 1

regions.each.with_index do |region, region_i|

  fewest_instructions = calc_sum_of_fewest_instructions(region)
  total *= fewest_instructions
end

puts total

# problem 2

# puts "----"
# a = [[1,2],[3,4]]
# puts a.dig(-1, 0)
# puts a.dig(0, -1)
# puts a.dig(2, 0)
# puts a.dig(0, 2)
# puts "----"
# exit

def manhattan_distance(robot, shelter)
  x, y = robot
  a, b = shelter

  (x - a).abs + (y - b).abs
end

def calc_distances_to_shelter(region, shelters)
  distances = region.map { |l| l.map { |v| nil } }

  shelters.each do |shelter|
    to_visit = [[shelter, 0]]

    while to_visit.count > 0
      pos, distance = to_visit.pop
      x, y = pos

      c = region.dig(y, x)
      next if c == '#'

      v = distances.dig(y, x)
      next if !v.nil? && v <= distance

      distances[y][x] = distance

      to_visit.push([[x, y + 1], distance + 1])
      to_visit.push([[x, y - 1], distance + 1])
      to_visit.push([[x + 1, y], distance + 1])
      to_visit.push([[x - 1, y], distance + 1])
    end
  end

  distances.each do |line|
    puts line.map { |v| v.nil? ? '##' : v.to_s.rjust(2, ' ') }.join(" ")
  end
  puts
  # exit

  distances
end

def calc_fewest_instructions_for_synced_robot(region, visited, robots, shelters)
  to_try = [[robots, 0, 1]]
  not_found_value = manhattan_distance(robots[0], shelters[0]) * 3
  puts "not_found_value=#{not_found_value}"
  best = not_found_value

  distances_to_shelter = calc_distances_to_shelter(region, shelters)

  seen = {}

  while to_try.count > 0
    robots, instructions, score = to_try.pop

    s = robots.flatten.join(',')
    already_seen = seen[s]
    next if !already_seen.nil? && already_seen <= instructions
    seen[s] = instructions

    if score == 0
      if best > instructions
        best = instructions
        puts "new best found: #{best}"
      end
      next
    end
    next if instructions >= best

    any_added = false

    [[-1, 0], [1, 0], [0, -1], [0, 1]].each do |dir|
      dir_x, dir_y = dir
      new_score = 0

      new_robots = []
      any_robot_moved = false
      robots.each do |robot|
        x, y = robot
        new_x = x + dir_x
        new_y = y + dir_y

        if region.dig(new_y, new_x) == '#'
          new_score += distances_to_shelter.dig(y, x)
          new_robots.push(robot)
          next
        end

        new_robots.push([new_x, new_y])
        new_score += distances_to_shelter.dig(new_y, new_x)
        any_robot_moved = true
      end

      if any_robot_moved
        to_try.push([new_robots, instructions + 1, new_score])
        any_added = true
      end
    end

    if any_added
      to_try = to_try.sort_by { |v| v[1] + v[2] * 128 }
    end
  end

  best == not_found_value ? nil : best
end

def calc_sum_of_fewest_instructions(region)
  region = region.map { |l| l.chars }

  robots = []
  shelters = []

  visited = region.map.with_index { |l, y| l.map.with_index { |c, x| c == '@' ? robots.push([x, y]) && nil : c == 'S' ? shelters.push([x, y]) && nil : nil } }

  shelters = shelters.sort_by { |s| s[0] }

  calc_fewest_instructions_for_synced_robot(region, visited, robots, shelters)
end

total = 1

regions.each.with_index do |region, region_i|
  puts "\nregion=#{region_i}"

  fewest_instructions = calc_sum_of_fewest_instructions(region)
  puts "instructions=#{fewest_instructions}"
  total *= fewest_instructions
end

puts total
