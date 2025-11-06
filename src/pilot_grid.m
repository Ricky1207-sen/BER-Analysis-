function pilots_idx = pilot_grid(Nfft, spacing) %Nfft is total number of lanes(subcarriers+unused divisions)
% returns pilot bin indices (MATLAB 1..Nfft), avoiding DC at index 1
idx = 1:spacing:Nfft; 
% remove DC (index 1) to avoid center
idx(idx==1) = [];   %to remove placing of pilot on DC component
pilots_idx = idx(:); %to get vertical distribution column of pilot placements
end
%pilot shows the way of bits movement