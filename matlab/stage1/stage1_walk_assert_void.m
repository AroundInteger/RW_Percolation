function stage1_walk_assert_void(bw_occ, Y)
%STAGE1_WALK_ASSERT_VOID  All wrapped positions lie on void sites (~bw_occ).
if ndims(Y) == 2
    pts = Y;
elseif size(Y, 3) > 1
    pts = [reshape(Y(:, :, :), [], 3)];
else
    pts = reshape(Y, [], 3);
end
for k = 1:size(pts, 1)
    x = pts(k, 1); y = pts(k, 2); z = pts(k, 3);
    if bw_occ(x, y, z)
        error('stage1:voidWalker', 'Walker on occupied site (%d,%d,%d) at step %d', ...
            x, y, z, k);
    end
end
end