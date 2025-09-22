% -------- Weighted edges (From, To, undirected distances in km) --------

% WESTERN PROVINCE
edge(colombo, kadawatha, 20).
edge(kadawatha, gampaha, 8).
edge(kadawatha, ambepussa, 50).
edge(colombo, panadura, 25).
edge(panadura, kalutara, 17).
edge(colombo, avissawella, 48).
edge(avissawella, ratnapura, 45).
edge(ratnapura, balangoda, 40).
edge(balangoda, badulla, 70).
edge(kegalle, ratnapura, 50).

% CENTRAL PROVINCE
edge(ambepussa, kegalle, 30).
edge(kegalle, kadugannawa, 40).
edge(kadugannawa, peradeniya, 25).
edge(peradeniya, kandy, 5).
edge(kandy, matale, 24).
edge(matale, naula, 15).
edge(naula, dambulla, 30).
edge(kandy, nuwaraeliya, 76).
edge(nuwaraeliya, hatton, 45).
edge(hatton, ginigathhena, 35).

% SOUTHERN PROVINCE
edge(kalutara, bentota, 35).
edge(bentota, galle, 40).
edge(galle, weligama, 30).
edge(weligama, matara, 14).
edge(matara, beliatta, 20).
edge(beliatta, hambantota, 60).

% NORTH WESTERN PROVINCE
edge(ambepussa, kurunegala, 40).
edge(kurunegala, puttalam, 50).
edge(kurunegala, polonnaruwa, 95).
edge(kurunegala, anuradhapura, 95).

% NORTH CENTRAL PROVINCE
edge(dambulla, anuradhapura, 68).
edge(dambulla, habarana, 20).
edge(habarana, polonnaruwa, 45).
edge(habarana, kantale, 40).
edge(kantale, trincomalee, 35).

% NORTHERN PROVINCE
edge(anuradhapura, vavuniya, 60).
edge(vavuniya, jaffna, 140).
edge(vavuniya, mannar, 80).
edge(vavuniya, kilinochchi, 60).
edge(kilinochchi, mullaitivu, 60).

% EASTERN PROVINCE
edge(polonnaruwa, batticaloa, 110).
edge(batticaloa, valachchenai, 35).
edge(batticaloa, ampara, 60).
edge(ampara, kalmunai, 25).
edge(mannar, puttalam, 160).

% UVA PROVINCE
edge(badulla, bandarawela, 28).
edge(bandarawela, haputale, 10).
edge(haputale, nuwaraeliya, 45).
edge(bandarawela, wellawaya, 30).
edge(wellawaya, monaragala, 25).
edge(monaragala, siyambalanduwa, 40).
edge(siyambalanduwa, ampara, 35).

% EXTRA LINKS
edge(colombo, galle, 119).    % coastal
edge(colombo, galle, 110).   % expressway
edge(colombo, kurunegala, 94).
edge(colombo, puttalam, 130).
edge(polonnaruwa, kantale, 50).
edge(polonnaruwa, trincomalee, 105).
edge(batticaloa, polonnaruwa, 125).



%----Blocked roads---------------

:- dynamic(blocked/2).

% -------Make them bidirectional-----------

connected(A,B,W) :-
	edge(A,B,W),
	\+ blocked(A,B),
	\+ blocked(B,A).

connected(A,B,W) :-
	edge(B,A,W),
	\+ blocked(A,B),
	\+ blocked(B,A).

% Add or remove block roads

block_road(A,B) :-
    retractall(blocked(A,B)),
    retractall(blocked(B,A)),
    assertz(blocked(A,B)),
    assertz(blocked(B,A)).

clear_blocked_roads :-
    retractall(blocked(_,_)).

% -------- BFS (shortest by number of edges) --------


bfs(Start, Goal, Path) :-
    bfs_queue([[Start]], Goal, Path).

bfs_queue([[Goal|Rest]|_], Goal, Path) :-
    reverse([Goal|Rest], Path).


bfs_queue([[Current|Rest]|Other], Goal, Path) :-
    findall([Next,Current|Rest],
            (connected(Current, Next, _),
             \+ member(Next, [Current|Rest])),
            NewPaths),
    append(Other, NewPaths, Updated),
    bfs_queue(Updated, Goal, Path).

% -------- DFS (depth-first search) --------


dfs(Start, Goal, Path) :-
    dfs_stack([[Start]], Goal, Path).

dfs_stack([[Goal|Rest]|_], Goal, Path) :-
    reverse([Goal|Rest], Path).
dfs_stack([[Current|Rest]|Other], Goal, Path) :-
    findall([Next,Current|Rest],
            (connected(Current, Next, _),
             \+ member(Next, [Current|Rest])),
            NewPaths),
    % push to FRONT to behave like a stack (LIFO)
    append(NewPaths, Other, Updated),
    dfs_stack(Updated, Goal, Path).

% -------- Path cost (sum distances along a path) --------


path_cost([_], 0).
path_cost([A,B|T], Cost) :-
    connected(A,B,W),
    path_cost([B|T], Rest),
    Cost is W + Rest.

% -------- Convenience predicates --------


shortest_bfs_path(Start, Goal, Path, Cost) :-
    bfs(Start, Goal, Path),
    path_cost(Path, Cost).

shortest_dfs_path(Start, Goal, Path, Cost) :-
    dfs(Start, Goal, Path),
    path_cost(Path, Cost).

% Heuristic values (perfect shortest path distances from colombo).

h(colombo, batticaloa, 350).
h(gampaha, batticaloa, 330).
h(kalutara, batticaloa, 380).
h(kandy, batticaloa, 200).
h(matale, batticaloa, 180).
h(dambulla, batticaloa, 140).
h(anuradhapura, batticaloa, 120).
h(trincomalee, batticaloa, 80).
h(ampara, batticaloa, 50).
h(batticaloa, batticaloa, 0).
h(matara, batticaloa, 220).
h(weligama, batticaloa, 230).
h(tangalle, batticaloa, 260).
h(ambalangoda, batticaloa, 240).
h(aluthgama, batticaloa, 380).
h(galle, batticaloa, 250).
h(ratnapura, batticaloa, 300).
h(balangoda, batticaloa, 280).
h(kegalle, batticaloa, 310).
h(badulla, batticaloa, 100).
h(monaragala, batticaloa, 70).
h(hatton, batticaloa, 180).
h(nuwara_eliya, batticaloa, 190).
h(ella, batticaloa, 140).
h(sigiriya, batticaloa, 100).
h(mihintale, batticaloa, 110).
h(puttalam, batticaloa, 400).
h(chilaw, batticaloa, 380).
h(vavuniya, batticaloa, 160).
h(jaffna, batticaloa, 300).
h(mullaitivu, batticaloa, 220).
h(mannar, batticaloa, 200).
h(polonnaruwa, batticaloa, 60).
h(hambantota, batticaloa, 140).
h(ja_ela, batticaloa, 340).
h(sri_jayawardenepura_kotte, batticaloa, 345).
h(wattala, batticaloa, 345).
h(beruwala, batticaloa, 380).
h(kalpitiya, batticaloa, 430).
h(negambo, batticaloa, 360).
h(panadura, batticaloa, 370).
h(tangalle, batticaloa, 260).

h(_,_, 0).

% --- A* Search ---


astar(Start, Goal, Path, Cost) :-
    h(Start, Goal, H0),
    astar_search([node(Start, [Start], 0, H0)], Goal, RevPath, Cost),
    reverse(RevPath, Path).

% If we reach the goal, succeed and cut (stop searching further)

astar_search([node(State, Path, G, _)|_], State, Path, G) :- !.

astar_search([node(State, Path, G, _)|Rest], Goal, FinalPath, Cost) :-
    findall(node(Next, [Next|Path], G1, F1),
            ( connected(State, Next, StepCost),
              \+ member(Next, Path),
              G1 is G + StepCost,
              h(Next, Goal, H),
              F1 is G1 + H ),
            Children),
    append(Rest, Children, OpenList),
    predsort(compare_nodes, OpenList, Sorted),   % sort by F value
    astar_search(Sorted, Goal, FinalPath, Cost).

compare_nodes(Order, node(_,_,_,F1), node(_,_,_,F2)) :-
	compare(Order, F1, F2).


