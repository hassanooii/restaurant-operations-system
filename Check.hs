import Restaurant

main :: IO ()
main = do
  let deliveries = summarizeAllDeliveries [(15,Feb,2026)]
      expenses = getDeliveryExpenses deliveries
      checks =
        [ subDays (1,Mar,2024) 1 == (29,Feb,2024)
        , subDays (1,Jan,2026) 1 == (31,Dec,2025)
        , deliveries == [((26,Jan,2026),[("rice",1,1.2)]),((14,Feb,2026),[("eggs",1,2),("flour",1,0.5)])]
        , abs (calculateTotalExpenses expenses - 3.7) < 0.001
        , countCategoryItems "Food Supplies" expenses == 3
        , mostPopularDish ["soup","cake","cake"] == ["cake"]
        , lookup (16,Feb,2026) (summarizeAllDeliveries [(17,Feb,2026)]) == Just [("eggs",1,2),("flour",3,1.5)]
        ]
  if and checks then putStrLn "Haskell checks passed" else error "Unexpected result"
