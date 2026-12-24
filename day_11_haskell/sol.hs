main :: IO ()
main = do
  contents <- readFile "sample.txt"
  putStrLn contents
