defmodule SmithyBeam.Json do
  @moduledoc false

  @doc "Encodes a subset of JSON (maps, lists, binaries, numbers, booleans, nil)."
  def encode!(value), do: IO.iodata_to_binary(encode_value(value, 0, false))

  @doc "Pretty-prints the same JSON subset with two-space indentation."
  def encode_pretty!(value), do: IO.iodata_to_binary(encode_value(value, 0, true)) <> "\n"

  defp encode_value(map, indent, pretty) when is_map(map) do
    pairs = Map.to_list(map)

    case pairs do
      [] ->
        "{}"

      _ ->
        inner_indent = indent + 1

        encoded =
          pairs
          |> Enum.map(fn {k, v} ->
            [
              indent_str(inner_indent, pretty),
              encode_string(to_string(k)),
              if(pretty, do: ": ", else: ":"),
              encode_value(v, inner_indent, pretty)
            ]
          end)
          |> Enum.intersperse(if(pretty, do: ",\n", else: ","))

        [
          "{",
          if(pretty, do: "\n", else: ""),
          encoded,
          if(pretty, do: "\n#{indent_str(indent, true)}", else: ""),
          "}"
        ]
    end
  end

  defp encode_value(list, indent, pretty) when is_list(list) do
    case list do
      [] ->
        "[]"

      _ ->
        inner_indent = indent + 1

        encoded =
          list
          |> Enum.map(fn v ->
            [indent_str(inner_indent, pretty), encode_value(v, inner_indent, pretty)]
          end)
          |> Enum.intersperse(if(pretty, do: ",\n", else: ","))

        [
          "[",
          if(pretty, do: "\n", else: ""),
          encoded,
          if(pretty, do: "\n#{indent_str(indent, true)}", else: ""),
          "]"
        ]
    end
  end

  defp encode_value(bin, _indent, _pretty) when is_binary(bin), do: encode_string(bin)
  defp encode_value(atom, _indent, _pretty) when is_atom(atom), do: encode_string(Atom.to_string(atom))
  defp encode_value(true, _indent, _pretty), do: "true"
  defp encode_value(false, _indent, _pretty), do: "false"
  defp encode_value(nil, _indent, _pretty), do: "null"
  defp encode_value(num, _indent, _pretty) when is_integer(num), do: Integer.to_string(num)
  defp encode_value(num, _indent, _pretty) when is_float(num), do: :erlang.float_to_binary(num, [:short])

  defp encode_string(bin) when is_binary(bin) do
    [?\", escape(bin), ?\"]
  end

  defp escape(""), do: ""
  defp escape(<<"\"", rest::binary>>), do: ["\\\"", escape(rest)]
  defp escape(<<"\\", rest::binary>>), do: ["\\\\", escape(rest)]
  defp escape(<<"\n", rest::binary>>), do: ["\\n", escape(rest)]
  defp escape(<<"\r", rest::binary>>), do: ["\\r", escape(rest)]
  defp escape(<<"\t", rest::binary>>), do: ["\\t", escape(rest)]
  defp escape(<<c::utf8, rest::binary>>), do: [<<c::utf8>>, escape(rest)]

  defp indent_str(_level, false), do: ""
  defp indent_str(level, true), do: String.duplicate("  ", level)
end
