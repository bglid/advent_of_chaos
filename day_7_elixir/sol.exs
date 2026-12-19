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
        # raise ArgumentError, "Unknown coord: #{from_id}"
        Map.put(coord_map, curr_id, %{})
    end
  end

  def eval_between(curr_id, from_id1, from_id2, tokens, coord_map) do
    case Map.fetch(coord_map, from_id1) do
      {:ok, %Coord{x: x, y: y}} ->
        [x_from, y_from] =
          tokens |> String.split(",", trim: true) |> Enum.map(&String.to_integer/1)

        new_x = x + x_from
        new_y = y + y_from
        Map.put(coord_map, curr_id, %Coord{id: curr_id, x: new_x, y: new_y})

      :error ->
        # raise ArgumentError, "Unknown coord: #{from_id}"
        Map.put(coord_map, curr_id, %{})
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
  def read_file(path) do
    path
    |> File.read!()
    |> String.replace("is", "")
    |> String.split("\n", trim: true)
    |> Enum.reduce(%{}, fn line, coords_map -> parse(line, coords_map) end)
  end

  def parse(line, coords_map) do
    tokens = String.split(line)
    # IO.inspect(tokens)
    keywords = Enum.find(tokens, fn tok -> tok in ["at", "from", "between"] end)
    # IO.inspect(keywords)
    coords = Enum.find(tokens, fn tok -> String.contains?(tok, ",") end)
    # IO.inspect(coords)
    ids = Enum.filter(tokens, fn tok -> Regex.match?(~r/^[A-Z]+$/, tok) end)
    # IO.inspect(ids)

    # [id] = tokens -- [keywords, coords]
    case {keywords, ids} do
      {"at", [id]} ->
        Coord.parse_coords(coords, id, coords_map)

      {"from", [a, b]} ->
        Coord.eval_from(a, b, coords, coords_map)

      {"between", [a, b, c]} ->
        Coord.eval_between(a, b, c, coords, coords_map)

      _ ->
        raise ArgumentError, "Bad instruction"
    end
  end
end

# Sol.read_file("sample.txt")

input = Sol.read_file("sample.txt")
IO.inspect(input)
# Sol.build_instr("sample.txt")
