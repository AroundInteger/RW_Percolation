function txt = stage1_read_text_file(path)
txt = '';
fid = fopen(path, 'r');
if fid < 0
    return;
end
line = fgetl(fid);
fclose(fid);
if ischar(line)
    txt = strtrim(line);
end
end