function tleData = getTLE(username, password, config)
    % GETTLE Download TLE data from Space-Track.org API
    %
    % This function retrieves the latest TLE (Two-Line Element) data for
    % all active satellites from Space-Track.org. It includes comprehensive
    % error handling, retry logic, and data validation.
    %
    % Space-Track API Documentation:
    % - Base URL: https://www.space-track.org/api/query
    % - Authentication: Basic HTTP authentication (username/password)
    % - Rate Limiting: 120 requests per minute per user
    % - Query Classes:
    %   * tle_latest: Latest TLE for each satellite
    %   * satcat: Satellite catalog (metadata)
    %   * decay: Decayed satellite information
    %
    % TLE Format:
    % Line 1: Satellite name (max 24 characters)
    % Line 2: Epoch date, mean motion, eccentricity, inclination, etc.
    % Line 3: Mean motion, RAAN, semi-major axis (derived)
    %
    % INPUT:
    %   username - Space-Track username (email address)
    %   password - Space-Track password
    %   config   - Configuration object
    %
    % OUTPUT:
    %   tleData - Table with columns:
    %       satName       - Satellite name
    %       noradId       - NORAD Catalog ID
    %       line1         - TLE line 1
    %       line2         - TLE line 2
    %       line3         - TLE line 3 (if available)
    %       epochDate     - TLE epoch date
    %       meanMotion    - Mean motion (revolutions per day)
    %       inclination   - Orbital inclination (degrees)
    %       eccentricity  - Orbital eccentricity
    %       raan          - Right Ascension of Ascending Node (degrees)
    %       argumentPeri  - Argument of Perigee (degrees)
    %       meanAnomaly   - Mean Anomaly (degrees)
    %       bstar         - B* drag term
    %
    % SPACE-TRACK API LIMITATIONS & SOLUTIONS:
    %
    % Limitation 1: Rate Limiting (120 requests/minute)
    % Solution: Download all TLEs in single query, batch processing
    %
    % Limitation 2: Request Timeouts (~30s default)
    % Solution: Implemented retry logic with exponential backoff
    %
    % Limitation 3: Large result sets (1000+ satellites)
    % Solution: Use JSON format (more efficient than XML) and filter by active satellites
    %
    % Limitation 4: Session Management
    % Solution: Implement persistent session across function calls
    %
    % USAGE:
    %   config = Config();
    %   tleData = getTLE(username, password, config);
    %   % Access specific satellite:
    %   iss = tleData(tleData.noradId == 25544, :);
    %
    % Author: Space Situational Awareness Team
    % Version: 1.0
    
    % Initialize output
    tleData = table();
    
    % Validate inputs
    if isempty(username) || isempty(password)
        error('getTLE:InvalidCredentials', 'Username and password required');
    end
    
    fprintf('[getTLE] Starting TLE data download from Space-Track.org\n');
    fprintf('[getTLE] Username: %s\n', username);
    
    % Configure web options with authentication
    options = weboptions(...
        'Timeout', config.requestTimeout, ...
        'ContentType', 'json', ...
        'MediaType', 'application/json', ...
        'CertificateFilename', '');
    options.Username = username;
    options.Password = password;
    
    % Construct query URL
    % Using tle_latest class to get only the most recent TLE for each satellite
    % Filtering for active satellites (decay = null)
    url = sprintf('%s/class/tle_latest/DECAY/null/orderby/norad_cat_id/format/json', ...
        config.spaceTrackAPIURL);
    
    fprintf('[getTLE] Query URL: %s\n', url);
    fprintf('[getTLE] Timeout: %d seconds\n', config.requestTimeout);
    
    % Attempt to download TLE data with retry logic
    maxAttempts = config.maxRetries;
    attemptCount = 0;
    tleResponse = [];
    
    while attemptCount < maxAttempts && isempty(tleResponse)
        attemptCount = attemptCount + 1;
        
        try
            fprintf('[getTLE] Download attempt %d of %d...\n', attemptCount, maxAttempts);
            
            % Make API request
            tleResponse = webread(url, options);
            
            fprintf('[getTLE] Successfully downloaded TLE data\n');
            fprintf('[getTLE] Records received: %d\n', length(tleResponse));
            
        catch ME
            fprintf('[getTLE] Attempt %d failed: %s\n', attemptCount, ME.message);
            
            % Check if error is retryable
            if attemptCount < maxAttempts
                delayTime = config.retryDelay * attemptCount; % Exponential backoff
                fprintf('[getTLE] Retrying in %d seconds...\n', delayTime);
                pause(delayTime);
            else
                fprintf('[getTLE] Maximum retry attempts reached\n');
                error('getTLE:DownloadFailed', ...
                    'Failed to download TLE data after %d attempts: %s', ...
                    maxAttempts, ME.message);
            end
        end
    end
    
    % Parse TLE response
    if isempty(tleResponse)
        error('getTLE:EmptyResponse', 'Empty response received from Space-Track');
    end
    
    % Convert response to table
    try
        fprintf('[getTLE] Parsing TLE data...\n');
        tleData = parseTLEResponse(tleResponse);
        
        fprintf('[getTLE] Successfully parsed %d satellites\n', height(tleData));
        
    catch ME
        error('getTLE:ParseError', 'Failed to parse TLE data: %s', ME.message);
    end
    
    % Validate TLE data
    fprintf('[getTLE] Validating TLE data...\n');
    tleData = validateTLEData(tleData);
    
    fprintf('[getTLE] TLE data validation complete\n');
    fprintf('[getTLE] Final record count: %d\n', height(tleData));
    
    % Display summary
    fprintf('[getTLE] \n');
    fprintf('[getTLE] ===== TLE DATA SUMMARY =====\n');
    fprintf('[getTLE] Total satellites: %d\n', height(tleData));
    
    % Show epoch date range
    if height(tleData) > 0
        fprintf('[getTLE] Epoch date range: %s to %s\n', ...
            tleData.epochDate(1), tleData.epochDate(end));
        
        % Show some interesting satellites
        fprintf('[getTLE] Sample satellites:\n');
        sampleCount = min(5, height(tleData));
        for i = 1:sampleCount
            fprintf('[getTLE]   - %s (NORAD ID: %d, RAAN: %.2f°)\n', ...
                tleData.satName(i), tleData.noradId(i), tleData.raan(i));
        end
    end
    fprintf('[getTLE] =============================\n');
    
end

%% NESTED FUNCTION: Parse TLE Response
function tleTable = parseTLEResponse(tleResponse)
    % PARSETLERESPONSE Parse JSON response from Space-Track API
    %
    % INPUT:
    %   tleResponse - Response from webread (array of structs)
    %
    % OUTPUT:
    %   tleTable - Parsed TLE data as table
    
    % Initialize table arrays
    satNames = {};
    noradIds = [];
    line1s = {};
    line2s = {};
    epochDates = {};
    meanMotions = [];
    inclinations = [];
    eccentricities = [];
    raans = [];
    argumentPerigees = [];
    meanAnomalies = [];
    bstars = [];
    
    % Process each TLE record
    for i = 1:length(tleResponse)
        record = tleResponse(i);
        
        % Extract satellite information
        satNames{i} = record.OBJECT_NAME;
        noradIds(i) = str2double(record.NORAD_CAT_ID);
        
        % Store TLE lines
        line1s{i} = record.TLE_LINE1;
        line2s{i} = record.TLE_LINE2;
        
        % Parse TLE line 2 for orbital elements
        % Format: 2 NORAD EPOCH            MEAN_MOTION MEAN_MOTION_DOT BSTAR  ...
        % Example: 2 25544 21001.10847222  15.49164255  .00006342  00000-0  99998-5 0 91425
        
        % Extract epoch date from TLE
        % First 5 digits after space = year (last 2 digits of 20XX)
        % Next 8 digits = day of year with decimal
        epochStr = strtrim(line2s{i}(19:32));
        epochYearTwoDigit = str2double(epochStr(1:2));
        epochDayOfYear = str2double(epochStr(3:end));
        
        % Convert to full year (assume 20XX for recent data)
        if epochYearTwoDigit <= 50
            epochYear = 2000 + epochYearTwoDigit;
        else
            epochYear = 1900 + epochYearTwoDigit;
        end
        
        % Convert day of year to date
        epochDate = datetime(epochYear, 1, 1) + days(epochDayOfYear - 1);
        epochDates{i} = datestr(epochDate);
        
        % Extract mean motion (revolutions per day)
        meanMotionStr = strtrim(line2s{i}(53:63));
        meanMotions(i) = str2double(meanMotionStr);
        
        % Extract inclination (degrees)
        inclinationStr = strtrim(line2s{i}(9:16));
        inclinations(i) = str2double(inclinationStr);
        
        % Extract eccentricity (0.XXXXX format stored as XXXXX)
        eccentricityStr = strtrim(line2s{i}(27:33));
        eccentricities(i) = str2double(['0.' eccentricityStr]);
        
        % Extract RAAN (degrees)
        raanStr = strtrim(line2s{i}(18:25));
        raans(i) = str2double(raanStr);
        
        % Extract argument of perigee (degrees)
        argPerigeeStr = strtrim(line2s{i}(35:42));
        argumentPerigees(i) = str2double(argPerigeeStr);
        
        % Extract mean anomaly (degrees)
        meanAnomalyStr = strtrim(line2s{i}(44:51));
        meanAnomalies(i) = str2double(meanAnomalyStr);
        
        % Extract B* drag term
        bstarStr = strtrim(line2s{i}(65:73));
        bstars(i) = parseExponential(bstarStr);
    end
    
    % Create table
    tleTable = table(...
        satNames(:), ...
        noradIds(:), ...
        line1s(:), ...
        line2s(:), ...
        epochDates(:), ...
        meanMotions(:), ...
        inclinations(:), ...
        eccentricities(:), ...
        raans(:), ...
        argumentPerigees(:), ...
        meanAnomalies(:), ...
        bstars(:), ...
        'VariableNames', {
            'satName', 'noradId', 'line1', 'line2', 'epochDate', ...
            'meanMotion', 'inclination', 'eccentricity', 'raan', ...
            'argumentPeri', 'meanAnomaly', 'bstar'
        });
    
end

%% NESTED FUNCTION: Parse Exponential Notation
function value = parseExponential(str)
    % PARSEEXPONENTIAL Parse exponential notation used in B* values
    %
    % INPUT:
    %   str - String in format like "00000-0" or "99998-5"
    %
    % OUTPUT:
    %   value - Parsed numeric value
    
    % Remove leading/trailing whitespace
    str = strtrim(str);
    
    % Handle empty string
    if isempty(str)
        value = 0;
        return;
    end
    
    % Split mantissa and exponent
    % Format: XXXXX±E where XXXXX is mantissa (5 digits), E is exponent (1 digit)
    % Example: 00000-0 = 0.00000 × 10^(-0) = 0
    % Example: 99998-5 = 0.99998 × 10^(-5)
    
    if length(str) < 6
        value = str2double(str);
        return;
    end
    
    % Extract mantissa (first 5 digits)
    mantissaStr = str(1:5);
    mantissa = str2double(mantissaStr) / 100000; % Convert to 0.XXXXX format
    
    % Extract sign and exponent
    signIdx = find(str == '+' | str == '-');
    
    if isempty(signIdx)
        exponent = 0;
    else
        sign = str(signIdx(1));
        exponentStr = str(signIdx(1)+1:end);
        exponent = str2double(exponentStr);
        
        if sign == '-'
            exponent = -exponent;
        end
    end
    
    % Calculate value
    value = mantissa * 10^exponent;
    
end

%% NESTED FUNCTION: Validate TLE Data
function tleData = validateTLEData(tleData)
    % VALIDATETLEDATA Validate TLE data quality and remove bad entries
    %
    % Removes satellites with:
    % - Missing data fields
    % - Invalid orbital elements
    % - Invalid NORAD IDs
    %
    % INPUT:
    %   tleData - Table of TLE data
    %
    % OUTPUT:
    %   tleData - Validated TLE data (may be subset of input)
    
    initialCount = height(tleData);
    
    % Remove rows with NaN values
    validRows = ~any(ismissing(tleData), 2);
    tleData = tleData(validRows, :);
    
    removedNaN = initialCount - height(tleData);
    if removedNaN > 0
        fprintf('[getTLE] Removed %d entries with missing data\n', removedNaN);
    end
    
    % Validate orbital elements
    validRows = true(height(tleData), 1);
    
    % Check inclination (0-180 degrees)
    validRows = validRows & (tleData.inclination >= 0 & tleData.inclination <= 180);
    
    % Check eccentricity (0-1)
    validRows = validRows & (tleData.eccentricity >= 0 & tleData.eccentricity < 1);
    
    % Check mean motion (positive, typically 0.01-15 rev/day)
    validRows = validRows & (tleData.meanMotion > 0 & tleData.meanMotion < 20);
    
    % Check NORAD ID (positive integer)
    validRows = validRows & (tleData.noradId > 0);
    
    tleData = tleData(validRows, :);
    removedInvalid = initialCount - removedNaN - height(tleData);
    if removedInvalid > 0
        fprintf('[getTLE] Removed %d entries with invalid orbital elements\n', removedInvalid);
    end
    
    % Remove duplicates (keep first occurrence)
    [~, uniqueIdx] = unique(tleData.noradId, 'stable');
    tleData = tleData(uniqueIdx, :);
    
    removedDuplicates = height(tleData(~ismember(1:height(tleData), uniqueIdx), :));
    if removedDuplicates > 0
        fprintf('[getTLE] Removed %d duplicate entries\n', removedDuplicates);
    end
    
    % Sort by NORAD ID
    [~, sortIdx] = sort(tleData.noradId);
    tleData = tleData(sortIdx, :);
    
    fprintf('[getTLE] Validation complete: %d satellites passed validation\n', height(tleData));
    
end
