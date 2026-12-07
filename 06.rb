require 'set'

# problem 1

input = File.read('06.input')

nodes = {}

input.split("\n").each do |line|
  id, other = line.split('-')
  id = id.to_i
  cs = other.split(',').map(&:to_i)
  nodes[id] ||= Set.new
  cs.each { |e| nodes[id].add(e) }
  cs.each { |e| nodes[e] ||= Set.new; nodes[e].add(id) }
end

conns = {}
nodes.keys.each do |key|
  conns[key] = nodes[key].to_a
end
nodes = nodes.keys.map { |id| { id: id, distances: {} } }


def fill(distances, node_id, nodes, conns, distance, max_dst)
  if distance > max_dst
    distances[node_id] = max_dst
    return
  end

  return if !distances[node_id].nil? && distances[node_id] <= distance

  distances[node_id] = distance

  node = nodes.find { |n| n[:id] == node_id }
  conns[node_id].each do |conn_id|
    fill(distances, conn_id, nodes, conns, distance + 1, max_dst)
  end
end

def fill_in_distances(node, nodes, conns, max_dst)
  fill(node[:distances], node[:id], nodes, conns, 0, max_dst)
  node[:distances].delete(node[:id])
end

max_len = Math.sqrt(nodes.size).to_i

corner_nodes = nodes.select { |n| conns[n[:id]].size == 2 }

fill_in_distances(corner_nodes[0], nodes, conns, max_len)
fill_in_distances(corner_nodes[1], nodes, conns, max_len)
fill_in_distances(corner_nodes[2], nodes, conns, max_len)

pos1 = corner_nodes[0][:distances].keys.select { |id| corner_nodes[0][:distances][id] == max_len - 1 }
pos2 = corner_nodes[1][:distances].keys.select { |id| corner_nodes[1][:distances][id] == max_len - 1 }
pos3 = corner_nodes[2][:distances].keys.select { |id| corner_nodes[2][:distances][id] == max_len - 1 }

puts "Part 1:"
puts pos1.intersection(pos2).intersection(pos3)[0]

# problem 2

node_2026 = nodes.find { |n| n[:id] == 2026 }
fill_in_distances(node_2026, nodes, conns, max_len * 2)

def set_node_coords(nodes, node_id, x, y)
  node = nodes.find { |n| n[:id] == node_id }
  node[:x] = x
  node[:y] = y
end

set_node_coords(nodes, 1, 47, 30)
set_node_coords(nodes, 2, 29, 59)
set_node_coords(nodes, 3, 56, 35)

def possible_coords(nodes, id, distance)
  node = nodes.find { |n| n[:id] == id }

  x = node[:x]
  y = node[:y]

  possible_coords = []

  (0..distance).to_a.each do |rx|
    ry = distance - rx.abs

    possible_coords.push([x + rx, y + ry])
    possible_coords.push([x + rx, y - ry])
    possible_coords.push([x - rx, y + ry])
    possible_coords.push([x - rx, y - ry])
  end

  possible_coords
end

pos1 = possible_coords(nodes, 1, node_2026[:distances][1])
pos2 = possible_coords(nodes, 2, node_2026[:distances][2])
pos3 = possible_coords(nodes, 3, node_2026[:distances][3])

puts "Part 2 possible solutions:"
pos1.intersection(pos2).intersection(pos3).sort.map { |v| v.join(',') }.each { |p| puts p }
