function relPct = getRelInputChangePct(SR, scenName)
    % מחזיר את אחוז השינוי היחסי שהוזן בפועל לפרמטר scenName.
    % הרצות חדשות (12/2026): השינוי היחסי נשמר ישירות ב-SR.RelChangePct (עם סימן).
    if isfield(SR, 'RelChangePct') && isa(SR.RelChangePct, 'containers.Map') && isKey(SR.RelChangePct, scenName)
        relPct = SR.RelChangePct(scenName);
    elseif isfield(SR, 'OrigParamValue') && isKey(SR.OrigParamValue, scenName) ...
            && SR.OrigParamValue(scenName) ~= 0
        % הרצות ישנות: הוספה מוחלטת של Dev לערך המקורי
        origVal = SR.OrigParamValue(scenName);
        relPct = (SR.DeviationUsed / origVal) * 100;
    else
        % נפילה לאחור לערים/תרחישים ישנים שעדיין לא רצו עם השמירה החדשה
        relPct = SR.DeviationUsed * 100; % = 10, ההתנהגות הישנה
    end
end
