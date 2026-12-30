:- consult('../prolog/demo.pl').
check :-
    Days = [day(15,2),day(16,2)],
    once(schedule_all_reservations(Days, S)),
    length(S,4),
    schedule_all_reservations(Days,S),
    member(res(day(15,2),morning,a,t1),S),
    \+ schedule_all_reservations([day(15,2)],_),
    needed_ingredients(S, L),
    member((day(15,2),A),L), length(A,11),
    member((day(16,2),B),L), length(B,16),
    needed_ingredients(S,L),
    writeln('Prolog checks passed').
