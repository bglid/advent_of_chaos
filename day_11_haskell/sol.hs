module Main where

import Control.Exception (handle)
import Control.Monad (unless)
import Data.Functor.Contravariant (Op (Op))
import Data.Map qualified as Map
import Distribution.Compat.Prelude qualified as Text.Read
import System.IO

data Opp = Add | Sub

data Cmp = Gt | Lt

data Expr = Lit Int | Var String | BinOp Expr Opp Expr

data Cond = Compare Expr Cmp Expr

data Stmt = Assign String Expr (Maybe Cond)

-- handles moving the statement result around AKA acc :)
type Acc = Map.Map String Int

main :: IO ()
-- main = withFile "sample.txt" ReadMode $ \file_handle -> repl file_handle (Map.insert "acc" 2026 Map.empty)
main = withFile "input.txt" ReadMode $ \file_handle -> repl file_handle (Map.insert "acc" 2026 Map.empty)

repl :: Handle -> Acc -> IO ()
repl file_handle acc_map =
  do
    eof <- hIsEOF file_handle
    if eof
      then
        print acc_map
      else do
        input <- hGetLine file_handle
        case parse input of
          Left s -> putStrLn s >> main
          Right s ->
            let acc_map' = (exec acc_map s)
             in case Map.lookup "acc" acc_map' of
                  Just num -> print num >> repl file_handle acc_map'
                  Nothing -> putStrLn "you suck" >> repl file_handle acc_map'

parse :: String -> Either String Stmt
parse = parse_tokens . words

parse_tokens :: [String] -> Either String Stmt
-- conditional situation
parse_tokens [acc, "=", a, op, b, "if", c, cmp, d] =
  Right (Assign "acc" (BinOp (parse_val a) (parse_op op) (parse_val b)) (Just (Compare (parse_val c) (parse_cmp cmp) (parse_val d))))
-- no conditional situation
parse_tokens [acc, "=", a, op, b] = Right (Assign "acc" (BinOp (parse_val a) (parse_op op) (parse_val b)) (Nothing))
-- trash situation
parse_tokens _ = Left "Invalid"

parse_val :: String -> Expr
parse_val s =
  case Text.Read.readMaybe s of
    Just n -> Lit n
    Nothing -> Var s

parse_op :: String -> Opp
parse_op "+" = Add
parse_op "-" = Sub

parse_cmp :: String -> Cmp
parse_cmp ">" = Gt
parse_cmp "<" = Lt

eval_expr :: Acc -> Expr -> Int
eval_expr acc e =
  case e of
    BinOp a Add b -> (eval_expr acc a) + (eval_expr acc b)
    BinOp a Sub b -> (eval_expr acc a) - (eval_expr acc b)
    Var s -> case Map.lookup "acc" acc of
      Just num -> num
      Nothing -> 0
    Lit n -> n

eval_condition :: Acc -> Cond -> Bool
eval_condition acc cond =
  case cond of
    Compare a Gt b -> (eval_expr acc a) > (eval_expr acc b)
    Compare a Lt b -> (eval_expr acc a) < (eval_expr acc b)

exec :: Acc -> Stmt -> Acc
exec acc_map (Assign "acc" e Nothing) = Map.insert "acc" (eval_expr acc_map e) acc_map
exec acc_map (Assign "acc" e (Just cond)) =
  case eval_condition acc_map cond of
    True -> Map.insert "acc" (eval_expr acc_map e) acc_map
    -- basically a noop
    False -> acc_map
