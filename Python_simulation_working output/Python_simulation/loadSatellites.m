function satArray = loadSatellites(sc, tleData, config)
% LOADSATELLITES Load satellites into satelliteScenario using a temporary
% multi-satellite TLE file.
%
% MATLAB R2026a accepts a TLE FILE, not two TLE strings.

if isempty(tleData)
    error("No satellites found.");
end

numSats = height(tleData);

fprintf("[loadSat] Loading %d satellites...\n", numSats);

%% Create one temporary TLE file containing every satellite

tleFile = fullfile(tempdir,"SSA_AllSatellites.tle");

fid = fopen(tleFile,'w');

if fid == -1
    error("Unable to create temporary TLE file.");
end

for k = 1:numSats

    fprintf(fid,"0 %s\n",tleData.satName{k});
    fprintf(fid,"%s\n",tleData.tleLine1{k});
    fprintf(fid,"%s\n",tleData.tleLine2{k});

end

fclose(fid);

fprintf("[loadSat] Temporary TLE file created:\n");
fprintf("          %s\n",tleFile);

%% Load every satellite at once

try

    satArray = satellite(sc,tleFile);

catch ME

    delete(tleFile);

    rethrow(ME);

end

%% Rename satellites

for k = 1:min(numel(satArray),numSats)

    try
        satArray(k).Name = tleData.satName{k};
    catch
    end

end

fprintf("[loadSat] Successfully loaded %d satellites.\n",numel(satArray));

%% Delete temporary file

if isfile(tleFile)
    delete(tleFile);
end

end