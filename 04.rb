input = File.read('04.input')

# problem 1

barcodes = input.split("\n")

def is_length_correct(chars, len)
  chunks = chars.each_slice(len).to_a

  chunks[0].each.with_index do |_c, idx|
    all_required = chunks.map { |ch| ch[idx] }.select { |s| s && s != '?' }.uniq
    return false if all_required.size > 1
  end

  true
end

def minimum_length(chars, len)
  return len if is_length_correct(chars, len)

  minimum_length(chars, len + 1)
end

puts barcodes.map { |code| minimum_length(code.chars, 1) }.sum

# problem 2

puts minimum_length(barcodes.join('').chars, 1)
