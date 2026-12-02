open Core
open Composition_infix

let loop = "roygbv"

let cost =
  lazy
    (let loop = String.to_array loop in
     let n = Array.length loop in
     let idx = List.init n ~f:Fn.id in
     List.cartesian_product idx idx
     |> List.map ~f:(fun (i, j) ->
            let d = (j - i + n) mod n in
            let d = if d = 0 then n else d in
            (Array.get loop i, (Array.get loop j, d)))
     |> Char.Map.of_alist_multi
     |> Map.map ~f:Char.Map.of_alist_exn)

let%expect_test "cost" =
  print_s [%sexp (force cost : int Char.Map.t Char.Map.t)];
  [%expect
    {|
    ((b ((b 6) (g 5) (o 3) (r 2) (v 1) (y 4)))
     (g ((b 1) (g 6) (o 4) (r 3) (v 2) (y 5)))
     (o ((b 3) (g 2) (o 6) (r 5) (v 4) (y 1)))
     (r ((b 4) (g 3) (o 1) (r 6) (v 5) (y 2)))
     (v ((b 5) (g 4) (o 2) (r 1) (v 6) (y 3)))
     (y ((b 2) (g 1) (o 5) (r 4) (v 3) (y 6)))) |}]

let part1 =
  List.fold
    ~init:(Char.of_string "r", 0)
    ~f:(fun (p, acc) c ->
      let cost =
        let cost = Map.find_exn (force cost) p in
        Map.find_exn cost c
      in
      (c, acc + cost))
  >> snd

let sorted =
  String.chop_prefix_exn loop ~prefix:"r"
  |> String.rev |> String.append "r" |> String.to_list
  |> List.mapi ~f:(fun idx c -> (c, idx))
  |> Char.Map.of_alist_exn

let%expect_test "sorted" =
  print_s [%sexp (sorted : int Char.Map.t)];
  [%expect {| ((b 2) (g 3) (o 5) (r 0) (v 1) (y 4)) |}]

let part2 =
  List.sort ~compare:(Comparable.lift Int.compare ~f:(Map.find_exn sorted))
  >> part1

let solve = function `Part_1 -> part1 | `Part_2 -> part2

let main () ~part =
  let input = In_channel.input_all Stdio.stdin in
  let arr = String.to_list input in

  let ans = solve part arr in

  print_s [%sexp (ans : int)]

let%expect_test _ =
  let input = "obbvb" in
  (* Part 1*)
  Utils.For_tests.with_stdin input ~f:(main ~part:`Part_1);
  [%expect {| 16 |}];
  (* Part 2*)
  let input = "rybryb" in
  Utils.For_tests.with_stdin input ~f:(main ~part:`Part_2);
  [%expect {| 32 |}]
