---- MODULE Contract ----
\* sync: 91c91cf54abfaf770aa294d3b76621a99158080e
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@91c91cf
\* anchor accepted: verification/model.k:5@91c91cf
\* anchor post: verification/model.k:5@91c91cf
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {1,3,5,9,11,13}
Observed == {1,3,5,9,11,13}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@91c91cf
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
