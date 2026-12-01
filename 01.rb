input = File.read('01.input')

# problem 1

counts = {}

input.split("\n").each do |line|
  counts[line] = (counts[line] || 0) + 1
end

puts counts.keys.map { |key| [key, counts[key]] }.sort_by { |v| -v[1] }[0..2].map { |v| v[0].to_i }.inject(1, :*)

# problem 2

puts counts.keys.map { |key| [key, counts[key]] }.sort_by { |v| v[1] }[0..2].map { |v| v[0].to_i }.inject(1, :*)
