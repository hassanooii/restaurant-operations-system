:- use_module(library(lists)).
:- use_module(library(aggregate)).
%a_predicate
check_staff(Day, Time, Reservations):-
    findall(TableName, member(res(Day, Time, _, TableName), Reservations), Matches),
    length(Matches, ReservedCount),
    staff(Day, StaffCount),
    ReservedCount =< StaffCount.


%b_predicate
% Case 1: Generation (When Schedule is a Variable)
schedule_all_reservations(Days, Schedule) :-
    var(Schedule),
    tables(Tables),
    findall(G, group(G, _, _), Groups),
    assign_gen(Groups, Days, Tables, [], Schedule).

% Case 2: Verification (When Schedule is already a List)
schedule_all_reservations(Days, Schedule) :-
    nonvar(Schedule),
    tables(Tables),
    % Verify the schedule manually through recursion
    verify_list(Schedule, Days, Tables),
    % Verify staff limits
    check_staff_verification(Days, Schedule).

% --- GENERATION HELPERS ---
assign_gen([], _, _, Acc, Acc).
assign_gen([GName|Rest], Days, Tables, Acc, Schedule) :-
    group(GName, Size, Time),
    member(D, Days),
    member(t(TName, Cap), Tables),
    Cap >= Size,
    \+ member(res(D, Time, _, TName), Acc),
    check_staff_inc(D, Time, Acc),
    assign_gen(Rest, Days, Tables, [res(D, Time, GName, TName)|Acc], Schedule).

check_staff_inc(Day, Time, Acc) :-
    staff(Day, Limit),
    aggregate_all(count, member(res(Day, Time, _, _), Acc), CurrentCount),
    CurrentCount < Limit.

% --- VERIFICATION HELPERS ---
verify_list([], _, _).
verify_list([res(D, Time, G, TName)|Rest], Days, Tables) :-
    member(D, Days),
    group(G, Size, Time),
    member(t(TName, Cap), Tables),
    Cap >= Size,
    verify_list(Rest, Days, Tables).

check_staff_verification([], _).
check_staff_verification([D|Ds], Schedule) :-
    staff(D, Limit),
    aggregate_all(count, member(res(D, morning, _, _), Schedule), MCount),
    MCount =< Limit,
    aggregate_all(count, member(res(D, evening, _, _), Schedule), ECount),
    ECount =< Limit,
    check_staff_verification(Ds, Schedule).


%c_predicate
group_ingredients(GroupName, Ingredients):-
	order(GroupName,Dishes),
	findall(Ingredient,(member(Dish, Dishes),recipe(Dish, DishRec),member(Ingredient, DishRec)), Ingredients).


%d_predict
% Case 1: Generation (when AllIngredients is a variable)
needed_ingredients(Reservations, AllIngredients) :-
    var(AllIngredients),
    extract_days(Reservations, Days),
    generate_list(Reservations, Days, AllIngredients).

% Case 2: Verification (when AllIngredients is provided)
needed_ingredients(Reservations, AllIngredients) :-
    nonvar(AllIngredients),
    extract_days(Reservations, Days),
    generate_list(Reservations, Days, RequiredList),
    verify_exact_counts(RequiredList, AllIngredients).

% --- Helper Predicates ---

extract_days([], []).
extract_days([res(D,_,_,_)|T], Days) :-
    extract_days(T, Rest),
    (member(D, Rest) -> Days = Rest ; Days = [D|Rest]).

generate_list(_, [], []).
generate_list(Res, [D|Ds], [(D, Ings)|Rest]) :-
    findall(Ing, (
        member(res(D, _, G, _), Res),
        order(G, Dishes),
        member(Dish, Dishes),
        recipe(Dish, RecipeIngs),
        member(Ing, RecipeIngs)
    ), Ings),
    generate_list(Res, Ds, Rest).

verify_exact_counts([], _).
verify_exact_counts([(Day, RequiredIngs)|Rest], ProvidedList) :-
    member((Day, ProvidedIngs), ProvidedList),
    length(RequiredIngs, L), length(ProvidedIngs, L),
    check_exact_ingredients(RequiredIngs, ProvidedIngs),
    verify_exact_counts(Rest, ProvidedList).

check_exact_ingredients([], _).
check_exact_ingredients([Ing|Rest], Provided) :-
    count(Ing, [Ing|Rest], ReqCount),
    count(Ing, Provided, ProvCount),
    ProvCount = ReqCount,
    delete(Rest, Ing, NewRest),
    check_exact_ingredients(NewRest, Provided).

count(_, [], 0).
count(X, [X|T], N) :- count(X, T, N1), N is N1 + 1.
count(X, [H|T], N) :- X \= H, count(X, T, N).




%e_predicate
write_reservations_to_csv(Filename, Schedule) :-
    open(Filename, write, Stream),
    write(Stream, 'Day,Month,Time,Group,Table\n'),
    write_res_rows(Stream, Schedule),
    close(Stream).

write_res_rows(_, []).
write_res_rows(S, [res(day(D, M), Time, G, T)|Rest]) :-
    format(S, '~w,~w,~w,~w,~w~n', [D, M, Time, G, T]),
    write_res_rows(S, Rest).


%f_predicate
write_ingredients_to_csv(Filename, AllIngredients) :-
    open(Filename, write, Stream),
    write(Stream, 'Day,Month,Ingredients\n'),
    write_ing_rows(Stream, AllIngredients),
    close(Stream).

write_ing_rows(_, []).
write_ing_rows(S, [(day(D, M), Ings)|Rest]) :-
    atomic_list_concat(Ings, ';', IngsString),
    format(S, '~w,~w,~w~n', [D, M, IngsString]),
	write_ing_rows(S, Rest).