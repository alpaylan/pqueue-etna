module Etna.Gens.QuickCheck where

import qualified Test.QuickCheck as QC

import Etna.Properties (MapMaybeArgs(..), MapEitherArgs(..), PrioMapMaybeArgs(..))

-- | Upstream pqueue's QuickCheck suite (tests/PQueueTests.hs) draws
-- fully arbitrary @[Int]@ and @[(Int,Int)]@ via the default Arbitrary
-- instance. We mirror that breadth by widening to a -1000..1000 value
-- range with lengths 0..50, matching sibling workloads' library-faithful
-- ranges. The bug shows up whenever the post-filter image of a
-- non-monotonic transform (odd -> Just(negate), even -> Nothing) is not
-- already in heap-traversal order — easy to hit on diverse inputs.

intRange :: (Int, Int)
intRange = (-1000, 1000)

gen_map_maybe_min_matches_list :: QC.Gen MapMaybeArgs
gen_map_maybe_min_matches_list = do
  n <- QC.choose (0, 50)
  xs <- QC.vectorOf n (QC.choose intRange)
  pure (MapMaybeArgs xs)

gen_map_either_min_partitions :: QC.Gen MapEitherArgs
gen_map_either_min_partitions = do
  n <- QC.choose (0, 50)
  xs <- QC.vectorOf n (QC.choose intRange)
  pure (MapEitherArgs xs)

gen_prio_map_maybe_with_key :: QC.Gen PrioMapMaybeArgs
gen_prio_map_maybe_with_key = do
  n <- QC.choose (0, 50)
  kvs <- QC.vectorOf n $ do
    k <- QC.choose intRange
    v <- QC.choose intRange
    pure (k, v)
  pure (PrioMapMaybeArgs kvs)
