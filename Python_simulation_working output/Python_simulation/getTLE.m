function tleData = getTLE(username, password, config)
    % GETTLE Download TLE data from Space-Track.org using Python Session
    %
    % Uses Python's requests library to authenticate and fetch TLE data
    % This bypasses authentication issues with MATLAB's webread
    %
    % INPUT:
    %   username - Space-Track username (email address)
    %   password - Space-Track password
    %   config   - Configuration object
    %
    % OUTPUT:
    %   tleData - Table with TLE information for all active satellites
    
    fprintf('[getTLE] Starting TLE data download from Space-Track.org\n');
    fprintf('[getTLE] Username: %s\n', username);
    
    % Validate inputs
    if isempty(username) || isempty(password)
        error('getTLE:InvalidCredentials', 'Username and password required');
    end
    
    % Import Python requests library
    try
        requests = py.importlib.import_module("requests");
        fprintf('[getTLE] Python requests module loaded successfully\n');
    catch ME
        error('getTLE:PythonError', 'Python requests module not available: %s', ME.message);
    end
    
    % Create a persistent session
    try
        session = requests.Session();
        fprintf('[getTLE] Creating authenticated session...\n');
        
        % Login payload
        payload = py.dict;
        payload{'identity'} = username;
        payload{'password'} = password;
        
        % Login to Space-Track
        loginURL = "https://www.space-track.org/ajaxauth/login";
        fprintf('[getTLE] Authenticating with Space-Track.org...\n');
        
        headers = py.dict;
        headers{'User-Agent'} = 'MATLAB SSA';
        
        resp = session.post( ...
            loginURL, ...
            pyargs( ...
                "data", payload, ...
                "headers", headers ...
            ) ...
        );
        
        statusCode = int32(resp.status_code);
        
        fprintf('[getTLE] Login response code: %d\n', statusCode);
        fprintf('[getTLE] Login response: %s\n', char(resp.reason));
        
        disp('========== LOGIN RESPONSE ==========');
        disp(char(resp.text));
        disp('====================================');
        
        disp('========== SESSION COOKIES ==========');
        disp(session.cookies.get_dict());
        disp('====================================');
        
        if statusCode ~= 200
            error('getTLE:AuthenticationFailed', ...
                'Failed to authenticate with Space-Track (Status: %d)', statusCode);
        end
        
        fprintf('[getTLE] Authentication successful\n');
        
    catch ME
        error('getTLE:SessionError', 'Failed to create authenticated session: %s', ME.message);
    end
    
    % Query TLE data using authenticated session
    try
        fprintf('[getTLE] Querying TLE data...\n');
        
        % Query URL - get all active satellites (DECAY_DATE = null means active)
        queryURL = ['https://www.space-track.org/basicspacedata/query/' ...
                       'class/gp/' ...
                       'DECAY_DATE/null-val/' ...
                       'OBJECT_TYPE/PAYLOAD/' ...
                       'orderby/NORAD_CAT_ID/' ...
                       'limit/200/' ...
                       'format/json'];

        
        fprintf('[getTLE] Query URL: %s\n', queryURL);
        fprintf('[getTLE] Timeout: %d seconds\n', config.requestTimeout);
        
        % Make the GET request with timeout
        resp = session.get( queryURL, ...
                            pyargs( ...
                                'headers', headers, ...
                                'timeout', int32(config.requestTimeout) ...
                            ) ...
                        );
        statusCode = int32(resp.status_code);
        disp('========== QUERY RESPONSE ==========');
        disp(char(resp.text));
        disp('====================================');
        fprintf('[getTLE] Query response code: %d\n', statusCode);
        
        if statusCode ~= 200
            error('getTLE:QueryFailed', ...
                'Failed to query TLE data (Status: %d)', statusCode);
        end
        
        % Parse JSON response
        fprintf('[getTLE] Parsing TLE response...\n');
        responseText = char(resp.text);
        
        if isempty(responseText)
            error('getTLE:EmptyResponse', 'Empty response received from Space-Track');
        end
        
        % Decode JSON
        try
            data = jsondecode(responseText);
        catch ME
            error('getTLE:JSONError', 'Failed to parse JSON response: %s', ME.message);
        end
        
        fprintf('[getTLE] Response contains %d satellite records\n', length(data));
        
        % Convert to table format
        tleData = convertSpaceTrackToTable(data);
        fprintf('[getTLE] Successfully parsed %d satellites\n', height(tleData));
        
    catch ME
        error('getTLE:DownloadError', 'Failed to download TLE data: %s', ME.message);
    end
    
    % Display summary
    fprintf('[getTLE] \n');
    fprintf('[getTLE] ===== TLE DATA SUMMARY =====\n');
    fprintf('[getTLE] Total satellites: %d\n', height(tleData));
    
    if height(tleData) > 0
        fprintf('[getTLE] Sample satellites:\n');
        sampleCount = min(5, height(tleData));
    
        for i = 1:sampleCount
            
            satName = tleData.satName{i};
            noradID = tleData.noradId(i);
    
            fprintf('[getTLE]   %d. %s (NORAD ID: %d)\n', ...
                i, satName, noradID);
        end
    end
    fprintf('[getTLE] =============================\n');
    
end

function tleTable = convertSpaceTrackToTable(data)

numSats = length(data);

satNames          = cell(numSats,1);
noradIds          = zeros(numSats,1);
epochDates        = cell(numSats,1);
tleLine1          = cell(numSats,1);
tleLine2          = cell(numSats,1);

for k = 1:numSats

    satNames{k}   = char(data(k).OBJECT_NAME);
    noradIds(k)   = str2double(char(data(k).NORAD_CAT_ID));
    epochDates{k} = char(data(k).EPOCH);

    tleLine1{k}   = char(data(k).TLE_LINE1);
    tleLine2{k}   = char(data(k).TLE_LINE2);

end

tleTable = table( ...
    satNames,...
    noradIds,...
    epochDates,...
    tleLine1,...
    tleLine2,...
    'VariableNames',{ ...
    'satName',...
    'noradId',...
    'epochDate',...
    'tleLine1',...
    'tleLine2'});

end
