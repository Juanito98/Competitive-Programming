open Core
open Composition_infix

module Button = struct
  type t =
    | Empty
    | Append of int (* [A] *)
    | Times of int (* [*A] *)
    | Divide of int (* [/A] *)
    | Replace of (int * int) (* [A->B]*)
    | Oct
    | Bksp
  [@@deriving sexp_of]

  let apply_button n =
    ( function
    | Empty -> n
    | Append x ->
        [ n; x ] |> List.map ~f:Int.to_string |> String.concat |> Int.of_string
    | Times x -> n * x
    | Divide x -> n / x
    | Replace (a, b) ->
        Int.to_string n
        |> String.substr_replace_all ~pattern:(Int.to_string a)
             ~with_:(Int.to_string b)
        |> Int.of_string
    | Oct -> sprintf "%#o" n |> Int.of_string
    | Bksp -> n / 10 )
    >> fun n' -> if n' >= 10000 then n else n'

  let rec apply ?(n = 0) = function
    | [] -> n
    | button :: tl ->
        let n = apply_button n button in
        apply ~n tl

  let parse = function
    | "bksp" -> Bksp
    | "oct" -> Oct
    | s when String.for_all s ~f:Char.is_digit ->
        let n = Int.of_string s in
        Append n
    | s when String.is_prefix s ~prefix:"*" ->
        let n = String.chop_prefix_exn s ~prefix:"*" |> Int.of_string in
        Times n
    | s when String.is_prefix s ~prefix:"/" ->
        let n = String.chop_prefix_exn s ~prefix:"/" |> Int.of_string in
        Divide n
    | s -> (
        match
          String.substr_replace_all s ~pattern:"->" ~with_:"-"
          |> String.split ~on:'-'
        with
        | [ a; b ] ->
            let a = Int.of_string a in
            let b = Int.of_string b in
            Replace (a, b)
        | _ -> failwith "unexpected button format")
end

let part1 buttons =
  let buttons = Button.Empty :: buttons in
  List.cartesian_product buttons buttons
  |> List.cartesian_product buttons
  |> List.map ~f:(fun (b1, (b2, b3)) -> Button.apply [ b1; b2; b3 ])
  |> Int.Set.of_list
  |> Set.sum (module Int) ~f:Fn.id

let part2 buttons =
  let rec gen ~reached = function
    | [] -> reached
    | hd :: tl ->
        if Set.mem reached hd then gen ~reached tl
        else
          let reached = Set.add reached hd in
          let l =
            tl
            @ (List.map buttons ~f:(Button.apply_button hd)
              |> List.filter ~f:(Set.mem reached >> not))
          in
          gen ~reached l
  in
  gen ~reached:(Set.empty (module Int)) [ 0 ] |> Set.sum (module Int) ~f:Fn.id

let solve = function `Part_1 -> part1 | `Part_2 -> part2

let main () ~part =
  let input = In_channel.input_all Stdio.stdin in

  let lines = String.split_lines input in
  List.iter lines ~f:(fun line ->
      let buttons =
        String.strip line |> String.split ~on:' '
        |> List.map
             ~f:
               (String.chop_prefix_exn ~prefix:"["
               >> String.chop_suffix_exn ~suffix:"]"
               >> Button.parse)
      in

      let ans = solve part buttons in

      print_s [%sexp (ans : int)])

let%expect_test _ =
  let input =
    {|
[9] [*9] [/2] [1->9] [oct] [bksp]
[*9] [0->5] [1->9] [*6] [9] [/2] [6] [oct] [bksp]
|}
  in
  (* Part 1*)
  Utils.For_tests.with_stdin input ~f:(main ~part:`Part_1);
  [%expect {|
    4268
    25131 |}];
  (* Part 2*)
  Utils.For_tests.with_stdin input ~f:(main ~part:`Part_2);
  [%expect {|
    35332647
    40235559 |}]
