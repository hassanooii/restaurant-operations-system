module Restaurant where
data Month = Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec   deriving (Show, Eq)

type Date = (Int, Month, Int)
type Price = Float
type Quantity = Int

type Supply = (String, Quantity, Price)
--      representing the name of the ingredient, quantity needed of that ingredient, and the total price of the needed quantity

type Delivery = (Date, [Supply])
-- date of delivery the restaurant will make and the required supply on that date.


data Ingredient =
    SimpleIngredient String  -- A basic ingredient
  | Recipe String [Ingredient] deriving (Show, Eq)
  -- An ingredient consisting of other ingredients


data Expense =
    Item String Price Date
    -- A single expense item
  | Category String [Expense]
  -- A category of expenses that could contain expenses or other categories.
  deriving (Show, Eq)


ingredient_info :: [(String, Int, Price)]
ingredient_info = [("rice", 20, 1.2), ("apples", 5, 5), ("flour", 1, 0.5), ("eggs",1, 2), ("butter", 3, 12), ("garlic", 11, 4.5), ("salt", 0,0.25), ("pepper", 66,0.75), ("sugar", 7, 6), ("goat_meat", 20, 1.2)]

shopping_list :: [(Date, [Ingredient])]
shopping_list = [((15,Feb,2026),
                    [SimpleIngredient "flour",
                     SimpleIngredient "eggs",
                     SimpleIngredient "rice"]),
                 ((17,Feb,2026),
                    [SimpleIngredient "sugar",
                     SimpleIngredient "butter",
                     SimpleIngredient "flour",
                     SimpleIngredient "flour",
                     (Recipe "dough" [(SimpleIngredient "flour"),
                                      (SimpleIngredient "eggs")])]),
                 ((5,Mar,2026),
                    [SimpleIngredient "salt",
                     SimpleIngredient "pepper",
                     SimpleIngredient "garlic"]) ]
--a_method
calculateDeliveryDates :: Date -> [Ingredient] -> [(Date, (String, Price))]
calculateDeliveryDates _ [] = []
calculateDeliveryDates reqDate (x:xs) = (process x) ++ calculateDeliveryDates reqDate xs
  where
    process (SimpleIngredient name) = [(deliveryDate, (name, price))]
      where
        (days, price) = getIngInfo name
        deliveryDate = subDays reqDate days

    process (Recipe name ingredients) =
        calculateDeliveryDates reqDate ingredients

getIngInfo :: String -> (Int, Price)
getIngInfo name = head [(days, price) | (n, days, price) <- ingredient_info, n == name]

isLeap :: Int -> Bool
isLeap y = (mod y 4 == 0 && mod y 100 /= 0) || (mod y 400 == 0)

daysInMonth :: Month -> Int -> Int
daysInMonth Feb y = if isLeap y then 29 else 28
daysInMonth m _ | m `elem` [Apr, Jun, Sep, Nov] = 30
                | otherwise = 31

subOneDay :: Date -> Date
subOneDay (1, Jan, y) = (31, Dec, y-1)
subOneDay (1, Feb, y) = (31, Jan, y)
subOneDay (1, Mar, y) = (daysInMonth Feb y, Feb, y)
subOneDay (1, Apr, y) = (31, Mar, y)
subOneDay (1, May, y) = (30, Apr, y)
subOneDay (1, Jun, y) = (31, May, y)
subOneDay (1, Jul, y) = (30, Jun, y)
subOneDay (1, Aug, y) = (31, Jul, y)
subOneDay (1, Sep, y) = (31, Aug, y)
subOneDay (1, Oct, y) = (30, Sep, y)
subOneDay (1, Nov, y) = (31, Oct, y)
subOneDay (1, Dec, y) = (30, Nov, y)
subOneDay (d, m, y)   = (d-1, m, y)

subDays :: Date -> Int -> Date
subDays d 0 = d
subDays d n = subDays (subOneDay d) (n-1)


--b_method
summarizeAllDeliveries :: [Date] -> [Delivery]
summarizeAllDeliveries dates = sortDeliveries (processDates dates)
  where
    -- Recursively processes the list of input dates to gather all deliveries
    processDates [] = []
    processDates (d:ds) = mergeDeliveries (groupForOneDate d) (processDates ds)

    -- Fetches ingredients for a date and calculates their specific delivery timelines
    groupForOneDate d = groupDeliveries (calculateDeliveryDates d (getIngredients d))

-- Recursively searches the shopping_list function for a specific Date
getIngredients :: Date -> [Ingredient]
getIngredients d = findInList d shopping_list
  where
    findInList _ [] = []
    findInList target ((date, ings):xs)
      | target == date = ings
      | otherwise      = findInList target xs

-- Converts the raw list from calculateDeliveryDates into the Delivery format
groupDeliveries :: [(Date, (String, Price))] -> [Delivery]
groupDeliveries [] = []
groupDeliveries ((d, (name, p)):xs) = insertDelivery (d, [(name, 1, p)]) (groupDeliveries xs)

-- Merges two lists of Deliveries together without creating duplicate Date entries
mergeDeliveries :: [Delivery] -> [Delivery] -> [Delivery]
mergeDeliveries [] list2 = list2
mergeDeliveries (x:xs) list2 = mergeDeliveries xs (insertDelivery x list2)

-- Inserts a Delivery into a list; if the Date exists, it merges the supply lists
insertDelivery :: Delivery -> [Delivery] -> [Delivery]
insertDelivery new [] = [new]
insertDelivery (d1, s1) ((d2, s2):rest)
  | d1 == d2  = (d1, combineSupplies s1 s2) : rest
  | otherwise = (d2, s2) : insertDelivery (d1, s1) rest

-- Merges two Supply lists by adding quantities and prices for matching ingredient names
combineSupplies :: [Supply] -> [Supply] -> [Supply]
combineSupplies [] s2 = s2
combineSupplies (x:xs) s2 = combineSupplies xs (addOneSupply x s2)

-- Adds a single supply item to a list, incrementing values if the name already exists
addOneSupply :: Supply -> [Supply] -> [Supply]
addOneSupply (n1, q1, p1) [] = [(n1, q1, p1)]
addOneSupply (n1, q1, p1) ((n2, q2, p2):ys)
  | n1 == n2  = (n1, q1 + q2, p1 + p2) : ys
  | otherwise = (n2, q2, p2) : addOneSupply (n1, q1, p1) ys

-- Final sorting: Chronological by date , then alphabetical by ingredient name
sortDeliveries :: [Delivery] -> [Delivery]
sortDeliveries ds = sortDates (map sortSuppliesInside ds)
  where
    -- Sorts ingredients alphabetically within each delivery
    sortSuppliesInside (date, supplies) = (date, sortAlphabetically supplies)

    -- Sort the Deliveries by Date
    sortDates [] = []
    sortDates (pivot:rest) =
        sortDates [x | x <- rest, compareDates (fst x) (fst pivot) == LT]
        ++ [pivot] ++
        sortDates [x | x <- rest, compareDates (fst x) (fst pivot) /= LT]

    -- Sort the Supplies by Name
    sortAlphabetically [] = []
    sortAlphabetically (pivot:rest) =
        sortAlphabetically [x | x <- rest, getSupplyName x < getSupplyName pivot]
        ++ [pivot] ++
        sortAlphabetically [x | x <- rest, getSupplyName x >= getSupplyName pivot]

    -- Helper to get the name from a Supply
    getSupplyName (name, _, _) = name

compareDates :: Date -> Date -> Ordering
compareDates (d1, m1, y1) (d2, m2, y2)
  | y1 /= y2  = compare y1 y2
  | m1 /= m2  = compare (monthToInt m1) (monthToInt m2)
  | otherwise = compare d1 d2


monthToInt :: Month -> Int
monthToInt Jan = 1
monthToInt Feb = 2
monthToInt Mar = 3
monthToInt Apr = 4
monthToInt May = 5
monthToInt Jun = 6
monthToInt Jul = 7
monthToInt Aug = 8
monthToInt Sep = 9
monthToInt Oct = 10
monthToInt Nov = 11
monthToInt Dec = 12


-- c_method
getDeliveryExpenses :: [Delivery] -> Expense
getDeliveryExpenses deliveries = Category "Food Supplies" (flattenDeliveries deliveries)

flattenDeliveries :: [Delivery] -> [Expense]
flattenDeliveries [] = []
flattenDeliveries (d:ds) = processSingleDelivery d ++ flattenDeliveries ds

processSingleDelivery :: Delivery -> [Expense]
processSingleDelivery (date, supplies) = map (\(name, quantity, price) -> Item name price date) supplies


-- d_method
mostPopularDish :: [String] -> [String]
mostPopularDish dishes = distinct(filter (\x -> length (filter (==x) dishes)== maxc) dishes)
        where maxc = foldr max 0 (map (\x -> length (filter (==x) dishes)) dishes)

distinct :: [String] -> [String]
distinct [] = []
distinct (x:xs) = x : distinct (filter (/= x) xs)


-- e_method
calculateTotalExpenses :: Expense -> Price
calculateTotalExpenses (Item _ price _) = price
calculateTotalExpenses (Category _ expenses) = sum (map calculateTotalExpenses expenses)


-- f_method
countCategoryItems :: String -> Expense -> Int
countCategoryItems _ (Item _ _ _) = 0
countCategoryItems targetName (Category name list)
    | targetName == name = countAllItems (Category name list)
    | otherwise = sum (map (countCategoryItems targetName) list)

countAllItems :: Expense -> Int
countAllItems (Item _ _ _) = 1
countAllItems (Category _ list) = sum (map countAllItems list)
