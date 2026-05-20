module Etna.Gens.Hedgehog where

import           Hedgehog (Gen)
import qualified Hedgehog.Gen as Gen
import qualified Hedgehog.Range as Range

import Etna.Properties (MapMaybeArgs(..), MapEitherArgs(..), PrioMapMaybeArgs(..))

-- | Widened to -1000..1000 with lengths 0..50 to match upstream
-- pqueue's QuickCheck suite, which draws fully arbitrary @[Int]@ via
-- the default Arbitrary instance. The bug surfaces whenever the
-- post-filter image of a non-monotonic transform is not already in
-- heap-traversal order.

intGen :: Gen Int
intGen = Gen.int (Range.linearFrom 0 (-1000) 1000)

gen_map_maybe_min_matches_list :: Gen MapMaybeArgs
gen_map_maybe_min_matches_list = do
  xs <- Gen.list (Range.linear 0 50) intGen
  pure (MapMaybeArgs xs)

gen_map_either_min_partitions :: Gen MapEitherArgs
gen_map_either_min_partitions = do
  xs <- Gen.list (Range.linear 0 50) intGen
  pure (MapEitherArgs xs)

gen_prio_map_maybe_with_key :: Gen PrioMapMaybeArgs
gen_prio_map_maybe_with_key = do
  kvs <- Gen.list (Range.linear 0 50) $ do
    k <- intGen
    v <- intGen
    pure (k, v)
  pure (PrioMapMaybeArgs kvs)
