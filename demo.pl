:- consult('restaurant.pl').
:- consult('sample.pl').

demo :-
    Days = [day(15,2),day(16,2)],
    once(schedule_all_reservations(Days, Schedule)),
    needed_ingredients(Schedule, Shopping),
    write_reservations_to_csv('demo-reservations.csv', Schedule),
    write_ingredients_to_csv('demo-shopping.csv', Shopping),
    writeln(Schedule), writeln(Shopping).
