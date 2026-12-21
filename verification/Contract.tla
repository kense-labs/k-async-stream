---- MODULE Contract ----
\* sync: 95f1a8a98fd8f08337143545f6c10e94285ecdc3
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@95f1a8a
\* anchor accepted: verification/model.k:5@95f1a8a
\* anchor post: verification/model.k:5@95f1a8a
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {3,4,5,6,7,8,11,12,13,14,15,16}
Observed == {3,4,5,6,7,8,11,12,13,14,15,16}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@95f1a8a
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
