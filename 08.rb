require 'set'

# problem 1

input = File.read('08.input')

def step_prediction(chain, size, step)
  chain.each do |v|
    break if v >= step * 2

    if v >= step
      chain.push(size + step - (v - step))
    end
  end

  chain
end

lines = input.split("\n")
seed = lines[0].split(': ')[1]
password_start = lines[1].split(': ')[1].to_i
password_length = lines[2].split(': ')[1].to_i

def solve(seed, password_start, password_length)
  arr = Array.new(password_length)

  seed.chars.each.with_index do |c, idx|
    chain = [seed.index(c) + 1] # char index, starting at 1
    current_length = seed.size
    step = 0

    while current_length < password_start + password_length
      step += 1
      step_prediction(chain, current_length, step)
      current_length += step
    end

    chain.each do |v|
      if v >= password_start && v < password_start + password_length
        arr[v - password_start] = c
      end
    end
  end

  arr.join
end

puts solve(seed, password_start, password_length)

# problem 2

# puts solve(seed, password_start + 100000000000000, password_length)
