%S00_DOWNLOAD Fetch the HTC 2022 data from Zenodo and verify the checksums.
root = setupPaths(); data = fullfile(root, 'data');
if ~isfolder(data), mkdir(data); end
base  = 'https://zenodo.org/records/8041800/files/';
files = {'htc2022_teaching_data.zip', '185a0ad518e4c6cd9c4153f6060ef327'
         'htc2022_test_data.zip',     'd3ec3cac33ee3872329a466b19ae8146'};
for k = 1:size(files,1)
    p = fullfile(data, files{k,1});
    if ~isfile(p)
        websave(p, [base files{k,1} '?download=1'], weboptions('Timeout', 600));
    end
    fid = fopen(p); bytes = fread(fid, inf, '*uint8'); fclose(fid);
    md = java.security.MessageDigest.getInstance('MD5'); md.update(bytes);
    h = lower(reshape(dec2hex(typecast(md.digest, 'uint8'), 2)', 1, []));
    assert(strcmp(h, files{k,2}), 'Checksum mismatch for %s', files{k,1});
    fprintf('%s: %.1f MB, MD5 verified\n', files{k,1}, numel(bytes)/1e6);
    unzip(p, data);
end
