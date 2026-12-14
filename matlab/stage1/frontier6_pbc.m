function fr = frontier6_pbc(occ)
%FRONTIER6_PBC  Linear indices of void sites 6-adjacent to occ on a periodic torus.
nbr = false(size(occ));
for ax = 1:3
    nbr = nbr | circshift(occ, 1, ax) | circshift(occ, -1, ax);
end
fr = find(nbr & ~occ);