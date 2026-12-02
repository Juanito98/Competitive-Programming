open Core

let f arr ~compare =
  let freq =
    List.map arr ~f:(fun x -> (x, 1))
    |> Map.of_alist_reduce (module Int) ~f:Int.( + )
    |> Map.to_alist |> List.sort ~compare
  in
  List.take freq 3 |> List.map ~f:fst |> List.reduce ~f:Int.( * )
  |> Option.value_exn

let part1 = f ~compare:(Comparable.reverse (Comparable.lift Int.compare ~f:snd))
let part2 = f ~compare:(Comparable.lift Int.compare ~f:snd)
let solve = function `Part_1 -> part1 | `Part_2 -> part2

let main () ~part =
  let input = In_channel.input_all Stdio.stdin in
  let arr = String.split_lines input |> List.map ~f:Int.of_string in

  let ans = solve part arr in

  print_s [%sexp (ans : int)]

let%expect_test _ =
  let input =
    {|
57
57
55
57
76
78
57
45
43
78
43
76
43
78
57
45
57
76
43
43
76
|}
  in
  (* Part 1*)
  Utils.For_tests.with_stdin input ~f:(main ~part:`Part_1);
  [%expect {| 186276 |}];
  (* Part 2*)
  Utils.For_tests.with_stdin input ~f:(main ~part:`Part_2);
  [%expect {| 193050 |}]
