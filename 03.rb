require 'set'

input = File.read('03.input')

# problem 1

trees = input.split("\n").map { |l| l.chars }

found = 0
trees.each.with_index do |row, y|
  row.each.with_index do |c, x|
    next if c != '#'

    len = 1
    max_len = trees.size - [x, y].max
    while max_len > len
      if trees.dig(y, x + len) == '#' && trees.dig(y + len, x) == '#' && trees.dig(y + len, x + len) == '#'
        found += 1
      end
      len += 1
    end
  end
end

puts found

# problem 2

trees_list = []
trees_map = {}

trees.each.with_index do |row, y|
  row.each.with_index do |c, x|
    next if c != '#'

    trees_map[x] ||= {}
    trees_map[x][y] = true
    trees_list.push([x, y])
  end
end

def rotate_vector(vector)
  x, y = vector

  [-y, x]
end

def apply_vector(x, y, vector)
  v_x, v_y = vector

  [x + v_x, y + v_y]
end

found = Set.new

found_hash = {}

trees_list.each do |tree|
  x, y = tree

  trees_after_and_bellow = trees_list.select { |v| v[0] >= x && v[1] >= y && (v[0] != x || v[1] != y) }

  trees_after_and_bellow.each do |tree2|
    x2, y2 = tree2

    v12 = [x2 - x, y2 - y]
    v23 = rotate_vector(v12)

    x3, y3 = apply_vector(x2, y2, v23)
    next unless trees_map.dig(x3, y3)

    v34 = rotate_vector(v23)

    x4, y4 = apply_vector(x3, y3, v34)
    next unless trees_map.dig(x4, y4)

    s = [[x, y], [x2, y2], [x3, y3], [x4, y4]].map { |a| a.join(',') }.sort.join(' ')
    found.add(s)
  end
end

puts found.size
