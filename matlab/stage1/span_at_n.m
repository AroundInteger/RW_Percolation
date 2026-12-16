function s = span_at_n(pkg, n, phase, ax, topo)
%SPAN_AT_N  Open-boundary face span at growth prefix n (axis 1=x,2=y,3=z).
if nargin < 5 || isempty(topo)
    topo = nbr6_pbc_build(pkg.L); %#ok<NASGU>
end
occ = lattice_occ_at_n(pkg, n);
if strcmpi(phase, 'void')
    mask = ~occ;
else
    mask = occ;
end
if isempty(ax)
    s = span_face_open_6(mask, 1) || span_face_open_6(mask, 2) || span_face_open_6(mask, 3);
elseif ischar(ax) || isstring(ax)
    switch lower(char(ax))
        case 'any'
            s = span_face_open_6(mask, 1) || span_face_open_6(mask, 2) || span_face_open_6(mask, 3);
        case 'all'
            s = span_face_open_6(mask, 1) && span_face_open_6(mask, 2) && span_face_open_6(mask, 3);
        otherwise
            error('ax tag must be any or all');
    end
else
    s = span_face_open_6(mask, ax);
end
end