# we have at (x,y), from distance, and between distance
defmodule Coord do
  defstruct [:id, :x, :y]

  @type t :: %__MODULE__{
          id: String.t(),
          x: integer(),
          y: integer()
        }

  def parse_coords(tokens, id, coords) do
    [x, y] = tokens |> String.split(",", trim: true) |> Enum.map(&String.to_integer/1)
    Map.put(coords, id, %Coord{id: id, x: x, y: y})
  end

  def eval_from(curr_id, from_id, tokens, coord_map) do
    case Map.fetch(coord_map, from_id) do
      {:ok, %Coord{x: x, y: y}} ->
        [x_from, y_from] =
          tokens |> String.split(",", trim: true) |> Enum.map(&String.to_integer/1)

        new_x = x + x_from
        new_y = y + y_from
        Map.put(coord_map, curr_id, %Coord{id: curr_id, x: new_x, y: new_y})

      :error ->
        coord_map
    end
  end

  def eval_between(curr_id, from_id1, from_id2, coord_map) do
    with {:ok, %Coord{x: x1, y: y1}} <- Map.fetch(coord_map, from_id1),
         {:ok, %Coord{x: x2, y: y2}} <- Map.fetch(coord_map, from_id2) do
      new_x = div(x1 + x2, 2)
      new_y = div(y1 + y2, 2)
      Map.put(coord_map, curr_id, %Coord{id: curr_id, x: new_x, y: new_y})
    else
      _ -> coord_map
    end
  end
end

# types???
defmodule Instruction do
  @type instruction ::
          {:at, Coord.t()}
          | {:from, Coord.t()}
          | {:between, Coord.t()}
end

defmodule Sol do
  def read_file(path, target) do
    path
    |> File.read!()
    |> String.replace("is", "")
    |> String.split("\n", trim: true)
    |> resolve(%{}, target)
  end

  def parse(line, coords_map) do
    tokens = String.split(line)
    keywords = Enum.find(tokens, fn tok -> tok in ["at", "from", "between"] end)
    coords = Enum.find(tokens, fn tok -> String.contains?(tok, ",") end)
    ids = Enum.filter(tokens, fn tok -> Regex.match?(~r/^[A-Z]+$/, tok) end)

    case {keywords, ids} do
      {"at", [id]} ->
        Coord.parse_coords(coords, id, coords_map)

      {"from", [a, b]} ->
        Coord.eval_from(a, b, coords, coords_map)

      {"between", [a, b, c]} ->
        Coord.eval_between(a, b, c, coords_map)

      _ ->
        raise ArgumentError, "Bad instruction"
    end
  end

  def resolve(lines, coords, target) do
    updated_map = Enum.reduce(lines, coords, &parse/2)

    case Map.fetch(updated_map, target) do
      {:ok, %Coord{} = coord} -> coord
      :error when updated_map == coords -> raise ArgumentError, "Can't resolve #{target}"
      # keep recursing until we get the coord we want
      :error -> resolve(lines, updated_map, target)
    end
  end
end

input = Sol.read_file("input.txt", "X")
IO.inspect(input)
