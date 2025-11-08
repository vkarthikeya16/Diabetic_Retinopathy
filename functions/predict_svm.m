function predictions = predict_svm(X, w, b)
%% PREDICT_SVM - Make predictions using trained SVM model
%
% Decision Function:
% ------------------
% f(x) = sign(w'x + b)
%
% If f(x) >= 0: class 1
% If f(x) < 0:  class 0
%
% Inputs:
%   X - Feature matrix (n_samples x n_features)
%   w - Trained weight vector (n_features x 1)
%   b - Trained bias term (scalar)
%
% Outputs:
%   predictions - Binary predictions {0, 1} (n_samples x 1)
%
% Author: MATLAB ML Engineer

    % Compute decision function
    decision_values = X * w + b;
    
    % Convert to {0, 1} labels
    predictions = double(decision_values >= 0);
end
