open Core
open Composition_infix

let f barcode =
  let n = String.length barcode in
  let barcode = String.to_list barcode in
  Sequence.init n ~f:(Int.( + ) 1)
  |> Sequence.find_exn ~f:(fun len ->
         List.filter_mapi barcode ~f:(fun pos char ->
             let%map.Option char =
               Option.some_if (not (Char.equal char '?')) char
             in
             (pos mod len, char))
         |> List.dedup_and_sort ~compare:[%compare: int * char]
         |> List.map ~f:fst
         |> List.contains_dup ~compare:Int.compare
         |> not)

let part1 = List.sum (module Int) ~f
let part2 = String.concat >> f
let solve = function `Part_1 -> part1 | `Part_2 -> part2

let main () ~part =
  let input = In_channel.input_all Stdio.stdin in
  let lines = String.split_lines input in

  let ans = solve part lines in

  print_s [%sexp (ans : int)]

let%expect_test _ =
  let input = {|
rgbrgbrgbr
?rv
o??v???y
??bg?v??
??b?????
???
|} in
  (* Part 1*)
  Utils.For_tests.with_stdin input ~f:(main ~part:`Part_1);
  [%expect {|
    16 |}];

  let input =
    {|
rro??
?g
?g???
??r?????
??g?
??
yy?v?o
???v
b?g??
?y??v?or
????r?o
??
?????
?r??v?r
|}
  in
  (* Part 2*)
  Utils.For_tests.with_stdin input ~f:(main ~part:`Part_2);
  [%expect {|
    16 |}]
