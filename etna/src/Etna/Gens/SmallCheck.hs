{-# LANGUAGE FlexibleInstances #-}
{-# LANGUAGE MultiParamTypeClasses #-}

module Etna.Gens.SmallCheck where

import qualified Test.SmallCheck.Series as SC

import Etna.Properties (MapMaybeArgs(..), MapEitherArgs(..), PrioMapMaybeArgs(..))

-- | SmallCheck enumerates by depth. We still keep the per-element pool
-- compact (random PBT backends use the wide -1000..1000 range; SmallCheck
-- has to enumerate exhaustively at each depth, so a wide pool blows up
-- combinatorially). The pool below contains both signs and both parities,
-- which is the only structural prerequisite for the non-monotonic
-- mapMaybe / mapEither bug. Length grows with depth up to 8 — enough to
-- have several surviving odd elements that disagree with heap-traversal
-- order for the witnesses' non-monotonic transform.

intPool :: [Int]
intPool = [-7, -5, -3, -2, -1, 0, 1, 2, 3, 5, 7]

series_list_int :: Monad m => SC.Series m [Int]
series_list_int = do
  n <- SC.generate (\d -> [0 .. min d 8])
  replicateA n (SC.generate (\_ -> intPool))
  where
    replicateA :: Applicative f => Int -> f a -> f [a]
    replicateA 0 _ = pure []
    replicateA k f = (:) <$> f <*> replicateA (k - 1) f

series_map_maybe_min_matches_list :: Monad m => SC.Series m MapMaybeArgs
series_map_maybe_min_matches_list = MapMaybeArgs <$> series_list_int

series_map_either_min_partitions :: Monad m => SC.Series m MapEitherArgs
series_map_either_min_partitions = MapEitherArgs <$> series_list_int

series_prio_map_maybe_with_key :: Monad m => SC.Series m PrioMapMaybeArgs
series_prio_map_maybe_with_key = do
  n <- SC.generate (\d -> [0 .. min d 6])
  kvs <- replicateA n $ do
    k <- SC.generate (\_ -> intPool)
    v <- SC.generate (\_ -> intPool)
    pure (k, v)
  pure (PrioMapMaybeArgs kvs)
  where
    replicateA :: Applicative f => Int -> f a -> f [a]
    replicateA 0 _ = pure []
    replicateA k f = (:) <$> f <*> replicateA (k - 1) f
