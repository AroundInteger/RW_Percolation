function s = stage1_add_idx_checksum_str(c)
%STAGE1_ADD_IDX_CHECKSUM_STR  Decimal string for logs / regression (full precision).
if isa(c, 'uint64')
    s = num2str(c);
else
    s = sprintf('%.0f', double(c));
end
end