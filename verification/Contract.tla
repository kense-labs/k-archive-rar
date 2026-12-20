---- MODULE Contract ----
\* sync: 40bc426a291d624e045cb70bd3bf9931e01dcd00
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@40bc426
\* anchor accepted: verification/model.k:5@40bc426
\* anchor post: verification/model.k:5@40bc426
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {1,3,5,9,11,13}
Observed == {1,3,5,9,11,13}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@40bc426
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====
