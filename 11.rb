require 'set'

# problem 1

input = File.read('11.input')

lines = input.split("\n")

instructions = []
lines.each do |line|
  line = line.split(' = ')[1]
  inst, cond = line.split(' if ')

  val1, oper, val2 = inst.split(' ')

  instruction = []

  instruction.push(val1 == 'acc' ? val1 : val1.to_i, oper, val2 == 'acc' ? val2 : val2.to_i)

  if cond
    _, oper, val = cond.split(' ')
    instruction.push(oper, val.to_i)
  end

  instructions.push(instruction)
end

def run_instruction(instruction, acc)
  val1, oper1, val2, oper2, val3 = instruction

  if oper2
    if oper2 == '>'
      return acc unless acc > val3
    else
      return acc unless acc < val3
    end
  end

  if oper1 == '+'
    if val1 == 'acc'
      acc + val2
    else
      val1 - acc
    end
  else
    if val1 == 'acc'
      acc + val2
    else
      val1 - acc
    end
  end
end

def run_inverse_instruction_calc(instruction, out)
  val1, oper1, val2, oper2, val3 = instruction

  if val1 == 'acc'
    if oper1 == '+'
      # out = acc + -359
      out - val2
    else
      # out = acc - 80
      out + val2
    end
  else
    if oper1 == '+'
      # out = -359 + acc
      out - val1
    else
      # out = -359 - acc
      val1 - out
    end
  end
end

def run_inverse_instruction(instruction, out)
  acc = run_inverse_instruction_calc(instruction, out)

  val1, oper1, val2, oper2, val3 = instruction

  return [acc] if oper2.nil?

  if oper2 == '>'
    values_out = acc > val3 ? [acc] : []

    if out <= val3
      values_out.push(out)
    end
  else
    values_out = acc < val3 ? [acc] : []

    if out >= val3
      values_out.push(out)
    end
  end

  values_out.uniq
end

def run_program(instructions, acc)
  instructions.each do |instruction|
    acc = run_instruction(instruction, acc)
  end
  acc
end

puts run_program(instructions, 2026)

# problem 2

goals = [[2026, instructions.count - 1]]

solutions = Set.new
explored = Set.new

while goals.count > 0
  goal = goals.pop

  next if explored.include?(goal)
  explored.add(goal)

  out, inst_id = goal
  if inst_id < 0
    solutions.add(out)
    next
  end

  instruction = instructions[inst_id]

  new_outs = run_inverse_instruction(instruction, out)

  new_outs.each do |new_out|
    goals.push([new_out, inst_id - 1])
  end
end

puts solutions.count
