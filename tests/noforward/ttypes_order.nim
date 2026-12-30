discard """
  matrix: "--experimental:noForwardDecls"
  output: '''
2 7
42
'''
"""
# enums that declare fields of the same name are not mutually dependent, and
# a type section waits for the types it uses, like an array index type
type Axis = enum
  leftX, leftY, leftTrigger, rightTrigger

type Button = enum
  a, b, leftTrigger, rightTrigger, unset

type Pad = object
  buttons: array[Button, bool]
  axes: array[Axis, float]
  name: string

proc name(p: Pad): string = p.name

var p = Pad(name: "x")
p.buttons[Button.leftTrigger] = true
echo ord(Button.leftTrigger), " ", sizeof(p.buttons) + name(p).len + 1

# the branch names of a sum type are declared by its type section, which can
# still use the types of later sections; sum types can share branch names
type Holder = ref object
  node: Node

type
  Node = ref object
    case
    of Leaf: val: Leaves
    of Pair: a, b: Node
  Named = object of RootObj

type Other = object
  case
  of Leaf: name: Leaves
  of Nothing: discard

type Leaves = int

proc sum(n: Node): int =
  case n
  of Leaf(v): v
  of Pair(a, b): sum(a) + sum(b)

let h = Holder(node: Pair(a: Leaf(val: 40), b: Leaf(val: 2)))
echo sum(h.node)
