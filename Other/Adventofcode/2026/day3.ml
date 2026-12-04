open Core

let is_hashtag_char = Char.equal (Char.of_string "#")

let dimensions mat =
  let n = Array.length mat in
  let m = Array.length (Array.get mat 0) in
  (n, m)

let is_hashtag mat i j =
  let n, m = dimensions mat in
  i < n && j < m && i >= 0 && j >= 0
  && is_hashtag_char (Array.get (Array.get mat i) j)

let part1 mat =
  let n, m = dimensions mat in
  let is_hashtag = is_hashtag mat in
  Array.foldi mat ~init:0 ~f:(fun i acc ->
      Array.foldi ~init:acc ~f:(fun j acc char ->
          let squares =
            if is_hashtag_char char then
              Sequence.init (min n m) ~f:(Int.( + ) 1)
              |> Sequence.count ~f:(fun delta ->
                     is_hashtag (i + delta) (j + delta)
                     && is_hashtag (i + delta) j
                     && is_hashtag i (j + delta))
            else 0
          in
          acc + squares))

let part2 mat =
  let is_hashtag = is_hashtag mat in
  Array.foldi mat ~init:0 ~f:(fun i1 acc ->
      Array.foldi ~init:acc ~f:(fun j1 acc char1 ->
          if is_hashtag_char char1 then
            Array.foldi mat ~init:acc ~f:(fun i2 acc row ->
                let squares =
                  Array.counti row ~f:(fun j2 char2 ->
                      j1 < j2 && i1 <= i2 && is_hashtag_char char2
                      &&
                      let dj = j2 - j1 in
                      let di = i2 - i1 in
                      is_hashtag (i2 + dj) (j2 - di)
                      && is_hashtag (i1 + dj) (j1 - di))
                in
                acc + squares)
          else acc))

let solve = function `Part_1 -> part1 | `Part_2 -> part2

let main () ~part =
  let input = In_channel.input_all Stdio.stdin in
  let mat =
    String.split_lines input |> List.map ~f:String.to_array |> List.to_array
  in

  let ans = solve part mat in

  print_s [%sexp (ans : int)]

let%expect_test _ =
  let input = {|
.##..
.##.#
.....
#.##.
..##.
|} in
  (* Part 1*)
  Utils.For_tests.with_stdin input ~f:(main ~part:`Part_1);
  [%expect {| 2 |}];
  (* Part 2*)
  let input = {|
#.###
.##.#
##.##
.#.#.
.##.#
|} in
  Utils.For_tests.with_stdin input ~f:(main ~part:`Part_2);
  [%expect {| 5 |}]
