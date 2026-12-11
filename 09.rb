require 'set'

# problem 1

input = File.read('09.input')

def is_connected(map, coords, direction)
  x, y = coords
  return false if x < 0 || y < 0 || x >= map[0].size || y >= map.size

  c = map.dig(y, x)

  connecting_shapes = {
    'top' => 'F7|',
    'bottom' => 'LJ|',
    'left' => 'LF-',
    'right' => '7J-',
  }

  connecting_shapes[direction].include?(c)
end

def is_empty(map, coords)
  x, y = coords
  return false if x < 0 || y < 0 || x >= map[0].size || y >= map.size

  c = map.dig(y, x)
  c == '.'
end

def is_blocked(map, coords, direction)
  x, y = coords
  return true if x < 0 || y < 0 || x >= map[0].size || y >= map.size

  connecting_shapes = {
    'top' => 'F7|',
    'bottom' => 'LJ|',
    'left' => 'LF-',
    'right' => '7J-',
  }

  c = map.dig(y, x)
  return false if c == '.' || connecting_shapes[direction].include?(c)

  true
end

def fill_in_circuit(circuit)
  to_settle = 0

  any_fixed = true
  while any_fixed
    any_fixed = false
    to_settle = 0

    circuit.each.with_index do |row, y|
      row.each.with_index do |c, x|
        next if c != '.'

        coords = [x, y]
        top = [x, y - 1]
        bottom = [x, y + 1]
        left = [x - 1, y]
        right = [x + 1, y]

        # corners

        if is_blocked(circuit, top, 'top') && is_blocked(circuit, left, 'left')
          circuit[y][x] = 'F'
          any_fixed = true
          next
        end

        if is_connected(circuit, top, 'top') && is_connected(circuit, left, 'left')
          circuit[y][x] = 'J'
          any_fixed = true
          next
        end

        if is_blocked(circuit, top, 'top') && is_blocked(circuit, right, 'right')
          circuit[y][x] = '7'
          any_fixed = true
          next
        end

        if is_connected(circuit, top, 'top') && is_connected(circuit, right, 'right')
          circuit[y][x] = 'L'
          any_fixed = true
          next
        end

        if is_blocked(circuit, bottom, 'bottom') && is_blocked(circuit, left, 'left')
          circuit[y][x] = 'L'
          any_fixed = true
          next
        end

        if is_connected(circuit, bottom, 'bottom') && is_connected(circuit, left, 'left')
          circuit[y][x] = '7'
          any_fixed = true
          next
        end

        if is_blocked(circuit, bottom, 'bottom') && is_blocked(circuit, right, 'right')
          circuit[y][x] = 'J'
          any_fixed = true
          next
        end

        if is_connected(circuit, bottom, 'bottom') && is_connected(circuit, right, 'right')
          circuit[y][x] = 'F'
          any_fixed = true
          next
        end

        # bars

        if is_connected(circuit, left, 'left') && is_connected(circuit, right, 'right')
          circuit[y][x] = '-'
          any_fixed = true
          next
        end

        if is_blocked(circuit, left, 'left') && is_blocked(circuit, right, 'right')
          circuit[y][x] = '|'
          any_fixed = true
          next
        end

        if is_connected(circuit, top, 'top') && is_connected(circuit, bottom, 'bottom')
          circuit[y][x] = '|'
          any_fixed = true
          next
        end

        if is_blocked(circuit, top, 'top') && is_blocked(circuit, bottom, 'bottom')
          circuit[y][x] = '-'
          any_fixed = true
          next
        end

        to_settle += 1
      end
    end
  end

  to_settle
end

def cost_of_circuit(circuit)
  cost = {
    '|' => 2,
    '-' => 3,
    'F' => 5,
    '7' => 7,
    'L' => 11,
    'J' => 13
  }

  total_cost = 0

  circuit.each.with_index do |row, y|
    row.each.with_index do |c, x|
      base_time = cost[c] || 0
      positional_cost = 1 + y + x * 1000
      total_cost += base_time * positional_cost
    end
  end

  total_cost
end

circuit = input.split("\n").map { |l| l.chars }

fill_in_circuit(circuit)

cost = cost_of_circuit(circuit)
puts cost

# problem 2

def find_candidate_for_random_guess(circuit)
  circuit.each.with_index do |row, y|
    row.each.with_index do |c, x|
      next if c != '.'

      coords = [x, y]
      top = [x, y - 1]
      bottom = [x, y + 1]
      left = [x - 1, y]
      right = [x + 1, y]

      c1 = is_connected(circuit, top, 'top') ? 1 : 0
      c2 = is_connected(circuit, bottom, 'bottom') ? 1 : 0
      c3 = is_connected(circuit, left, 'left') ? 1 : 0
      c4 = is_connected(circuit, right, 'right') ? 1 : 0
      return [nil, nil] if c1 + c2 + c3 + c4 >= 2

      b1 = is_blocked(circuit, top, 'top') ? 1 : 0
      b2 = is_blocked(circuit, bottom, 'bottom') ? 1 : 0
      b3 = is_blocked(circuit, left, 'left') ? 1 : 0
      b4 = is_blocked(circuit, right, 'right') ? 1 : 0
      return [nil, nil] if b1 + b2 + b3 + b4 > 2
    end
  end

  circuit.each.with_index do |row, y|
    row.each.with_index do |c, x|
      next if c != '.'

      coords = [x, y]
      top = [x, y - 1]
      bottom = [x, y + 1]
      left = [x - 1, y]
      right = [x + 1, y]

      c1 = is_connected(circuit, top, 'top')
      c2 = is_connected(circuit, bottom, 'bottom')
      c3 = is_connected(circuit, left, 'left')
      c4 = is_connected(circuit, right, 'right')

      e1 = is_empty(circuit, top)
      e2 = is_empty(circuit, bottom)
      e3 = is_empty(circuit, left)
      e4 = is_empty(circuit, right)

      if c1
        possibilities = []
        if e2
          possibilities.push('|')
        end
        if e3
          possibilities.push('J')
        end
        if e4
          possibilities.push('L')
        end
        return [[x, y], possibilities]
      end

      if c2
        possibilities = []
        if e1
          possibilities.push('|')
        end
        if e3
          possibilities.push('7')
        end
        if e4
          possibilities.push('F')
        end
        return [[x, y], possibilities]
      end

      if c3
        possibilities = []
        if e1
          possibilities.push('J')
        end
        if e2
          possibilities.push('7')
        end
        if e4
          possibilities.push('-')
        end
        return [[x, y], possibilities]
      end

      if c4
        possibilities = []
        if e1
          possibilities.push('L')
        end
        if e2
          possibilities.push('F')
        end
        if e3
          possibilities.push('-')
        end
        return [[x, y], possibilities]
      end
    end
  end

  [nil, nil]
end

def is_all_connected(circuit)
  map = circuit.map { |l| l.map { |v| v == '#' } }

  to_paint = [[0, 0]]

  while to_paint.count > 0
    x, y = to_paint.pop
    next if x < 0 || y < 0 || x >= circuit[0].size || y >= circuit.size
    next if map[y][x]

    map[y][x] = true
    c = circuit[y][x]

    if c == '|'
      to_paint.push([x, y - 1])
      to_paint.push([x, y + 1])
      next
    end
    if c == '-'
      to_paint.push([x - 1, y])
      to_paint.push([x + 1, y])
      next
    end
    if c == 'F'
      to_paint.push([x + 1, y])
      to_paint.push([x, y + 1])
      next
    end
    if c == '7'
      to_paint.push([x - 1, y])
      to_paint.push([x, y + 1])
      next
    end
    if c == 'J'
      to_paint.push([x, y - 1])
      to_paint.push([x - 1, y])
      next
    end
    if c == 'L'
      to_paint.push([x, y - 1])
      to_paint.push([x + 1, y])
      next
    end
  end

  any_not_connected = map.any? { |l| l.any? { |c| !c } }
  !any_not_connected
end

to_settle = fill_in_circuit(circuit)
to_solve = [[circuit, to_settle]]

while to_solve.size > 0
  to_solve = to_solve.sort_by { |v, s| -s }
  this_circuit, this_to_settle = to_solve.pop

  pos, lines = find_candidate_for_random_guess(this_circuit)
  next if pos.nil?

  lines.each do |char|
    x, y = pos

    new_circuit = this_circuit.map { |l| l.dup }
    new_circuit[y][x] = char

    to_settle = fill_in_circuit(new_circuit)
    if to_settle == 0
      if is_all_connected(new_circuit)
        puts cost
        exit
      end
      next
    end
    if to_settle != this_to_settle
      to_solve.push([new_circuit, to_settle])
    end
  end
end

puts 'not found'
