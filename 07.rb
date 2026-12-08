require 'set'

# problem 1

input = File.read('07.input')

known_locations = {}
offset_instructions = []
between_instructions = []
id = 0

input.split("\n").each do |line|
  if line.include?(' is at ')
    name, coords = line.split(' is at ')
    x, y = coords.split(',')
    x = x.to_i
    y = y.to_i

    known_locations[name] = [x, y]
  end

  if line.include?(' from ')
    name, rest = line.split(' is ')
    coords, from_name = rest.split(' from ')
    x, y = coords.split(',')
    x = x.to_i
    y = y.to_i

    id += 1
    offset_instructions.push([name, from_name, [x, y], id])
    offset_instructions.push([from_name, name, [-x, -y], id])
  end

  if line.include?(' is between ')
    name, rest = line.split(' is between ')
    between_a, between_b = rest.split(' and ')

    id += 1
    between_instructions.push([name, between_a, between_b, id])
  end
end

def solve_for(name, known_locations, offset_instructions, between_instructions, chain)
  resolved = known_locations[name]
  return resolved if resolved

  instructions = offset_instructions.select { |i| i[0] == name }

  instructions.each do |offset_instruction|
    _, from_name, offset, id = offset_instruction
    next if chain.include?(id)

    new_chain = chain.dup
    new_chain.add(id)
    resolved_from_name = solve_for(from_name, known_locations, offset_instructions, between_instructions, new_chain)

    if resolved_from_name
      x, y = resolved_from_name
      ox, oy = offset
      coord = [x + ox, y + oy]

      known_locations[name] = coord
      return coord
    end
  end

  instructions = between_instructions.select { |i| i[0] == name }

  instructions.each do |between_instruction|
    _, between_a, between_b, id = between_instruction

    next if chain.include?(id)

    new_chain = chain.dup
    new_chain.add(id)
    resolved_a = solve_for(between_a, known_locations, offset_instructions, between_instructions, new_chain)

    new_chain = chain.dup
    new_chain.add(id)
    resolved_b = solve_for(between_b, known_locations, offset_instructions, between_instructions, new_chain)

    if resolved_a && resolved_b
      x1, y1 = resolved_a
      x2, y2 = resolved_b
      coord = [(x1 + x2) / 2, (y1 + y2) / 2]

      known_locations[name] = coord
      return coord
    end
  end

  nil
end

puts solve_for('SHOVEL', known_locations, offset_instructions, between_instructions, Set.new).join(',')
