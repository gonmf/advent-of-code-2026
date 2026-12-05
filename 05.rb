require 'set'

input = File.read('05.input')

# problem 1

def press_button(button, value)
  c = button[0]
  init_value = value

  if c == '*'
    value = (value.to_i * button.slice(1, button.size).to_i).to_s
  elsif c == '/'
    value = (value.to_i / button.slice(1, button.size).to_i).to_s
  elsif button.split('->').size == 2
    from, to = button.split('->')
    value = value.to_i.to_s.gsub(from, to)
  elsif button == 'oct'
    value = value.to_i.to_s(8)
  elsif button == 'bksp'
    value = value.size > 0 ? value.slice(0, value.size - 1) : '0'
  else
    value = "#{value}#{button}".to_i.to_s
  end

  value.size > 4 ? init_value : value
end

allowed_buttons = input.strip.gsub!('[', '').gsub!(' ', '').split(']').select { |s| s }
total = 0
sols = Set.new

allowed_buttons.each do |btn1|
  val1 = press_button(btn1, '0')

  sols.add(val1.to_i)

  allowed_buttons.each do |btn2|
    val2 = press_button(btn2, val1)

    sols.add(val2.to_i)

    allowed_buttons.each do |btn3|
      val3 = press_button(btn3, val2)

      sols.add(val3.to_i)
    end
  end
end

puts sols.uniq.sum

# problem 2

sols = Set.new
stack = ['0']

while stack.any?
  value = stack.pop

  allowed_buttons.each do |btn|
    modified = press_button(btn, value)
    next if sols.include?(modified)

    sols.add(modified)
    stack.push(modified)
  end
end

puts sols.to_a.map(&:to_i).sum
