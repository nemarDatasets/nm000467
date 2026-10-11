function rms_binned(path2output_matlab)

subID = {'subj0','subj3','subj4'};
cd(path2output_matlab)

for s=1:3
    disp(['analysis for ',subID{s}, ', with id= ',num2str(s)])

if s==1
    load([path2output_matlab, '/measured_s0.mat'])
    rms_bip = measured_s0.rms_bip; 
    clear measured_s0
    
    load([path2output_matlab, '/nan_s0'])
    nan_idx = nan_s0;
    clear nan_s0
    
    load([path2output_matlab, '/dt_bin_s0'])
    dist_bin = dt_bin_s0.dist_bin;
    csf_bin = dt_bin_s0.csf_bin;
    gray_bin = dt_bin_s0.gray_bin;
    white_bin = dt_bin_s0.white_bin;
    clear dt_bin_s0
    
    load([path2output_matlab, '/abs_err_s0_3c'])
    abs_err_3c = abs_err_s0_3c;
    clear abs_err_s0_3c
    
    load([path2output_matlab, '/abs_err_s0_4c'])
    abs_err_4c = abs_err_s0_4c;
    clear abs_err_s0_4c
    
    load([path2output_matlab, '/abs_err_s0_5c'])
    abs_err_5c = abs_err_s0_5c;
    clear abs_err_s0_5c
    
elseif s==2
    
    load([path2output_matlab, '/measured_s3.mat'])
    rms_bip = measured_s3.rms_bip; 
    clear measured_s3
    
    load([path2output_matlab, '/nan_s3'])
    nan_idx = nan_s3;
    clear nan_s3
    
    load([path2output_matlab, '/dt_bin_s3'])
    dist_bin = dt_bin_s3.dist_bin;
    csf_bin = dt_bin_s3.csf_bin;
    gray_bin = dt_bin_s3.gray_bin;
    white_bin = dt_bin_s3.white_bin;
    clear dt_bin_s3
    
    load([path2output_matlab, '/abs_err_s3_3c'])
    abs_err_3c = abs_err_s3_3c;
    clear abs_err_s3_3c
    
    load([path2output_matlab, '/abs_err_s3_4c'])
    abs_err_4c = abs_err_s3_4c;
    clear abs_err_s3_4c
    
    load([path2output_matlab, '/abs_err_s3_5c'])
    abs_err_5c = abs_err_s3_5c;
    clear abs_err_s3_5c
    
    
elseif s==3
        
    load([path2output_matlab, '/measured_s4.mat'])
    rms_bip = measured_s4.rms_bip; 
    clear measured_s4
    
    load([path2output_matlab, '/nan_s4'])
    nan_idx = nan_s4;
    clear nan_s4
    
    load([path2output_matlab, '/dt_bin_s4'])
    dist_bin = dt_bin_s4.dist_bin;
    csf_bin = dt_bin_s4.csf_bin;
    gray_bin = dt_bin_s4.gray_bin;
    white_bin = dt_bin_s4.white_bin;
    clear dt_bin_s4
    
    load([path2output_matlab, '/abs_err_s4_3c'])
    abs_err_3c = abs_err_s4_3c;
    clear abs_err_s4_3c
    
    load([path2output_matlab, '/abs_err_s4_4c'])
    abs_err_4c = abs_err_s4_4c;
    clear abs_err_s4_4c
    
    load([path2output_matlab, '/abs_err_s4_5c'])
    abs_err_5c = abs_err_s4_5c;
    clear abs_err_s4_5c

end
%% dist
rms = rms_bip(:);
rms = rms(~isnan(rms));
rms_help = zeros(length(unique(dist_bin)),1);

rms_bin = 0;
for i =1:max(unique(dist_bin))
    
    rms_help(i) = nanmean(nanmean(rms(dist_bin==i)));
    if ~isnan(rms_help(i))
    bla = dist_bin==i;
    bla2 = bla.* rms_help(i);
    rms_bin = rms_bin + bla2;
    end
    
end

%% csf

rms = rms_bip(:);
rms = rms(~isnan(rms));
rms_help = zeros(length(unique(csf_bin)),1);


rms_bin_csf = 0;
for i =1:max(unique(csf_bin))
    
    rms_help(i) = nanmean(nanmean(rms(csf_bin==i)));
    if ~isnan(rms_help(i))
    bla = csf_bin==i;
    bla2 = bla.* rms_help(i);
    rms_bin_csf = rms_bin_csf + bla2;
    end
    
end


%% gray

rms = rms_bip(:);
rms = rms(~isnan(rms));
rms_help = zeros(length(unique(gray_bin)),1);


rms_bin_gray = 0;
for i =1:max(unique(gray_bin))
    
    rms_help(i) = nanmean(nanmean(rms(gray_bin==i)));
    if ~isnan(rms_help(i))
    bla = gray_bin==i;
    bla2 = bla.* rms_help(i);
    rms_bin_gray = rms_bin_gray + bla2;
    end
    
end


%% white

rms = rms_bip(:);
rms = rms(~isnan(rms));
rms_help = zeros(length(unique(white_bin)),1);


rms_bin_white = 0;
for i =1:max(unique(white_bin))
    
    rms_help(i) = nanmean(nanmean(rms(white_bin==i)));
    if ~isnan(rms_help(i))
    bla = white_bin==i;
    bla2 = bla.* rms_help(i);
    rms_bin_white = rms_bin_white + bla2;
    end
    
end

%% csf
if s==1

    abs_err_nan_3c = abs_err_3c(:);
    abs_err_nan_3c = abs_err_nan_3c(~nan_idx);
    rel_err_s0_3c_csf = 100*abs_err_nan_3c./rms_bin_csf;

    abs_err_nan_4c = abs_err_4c(:);
    abs_err_nan_4c = abs_err_nan_4c(~nan_idx);
    rel_err_s0_4c_csf = 100*abs_err_nan_4c./rms_bin_csf;

    abs_err_nan_5c = abs_err_5c(:);
    abs_err_nan_5c = abs_err_nan_5c(~nan_idx);
    rel_err_s0_5c_csf = 100*abs_err_nan_5c./rms_bin_csf;

    save rel_err_s0_3c_csf rel_err_s0_3c_csf
    save rel_err_s0_4c_csf rel_err_s0_4c_csf
    save rel_err_s0_5c_csf rel_err_s0_5c_csf

elseif s==2
    abs_err_nan_3c = abs_err_3c(:);
    abs_err_nan_3c = abs_err_nan_3c(~nan_idx);
    rel_err_s3_3c_csf = 100*abs_err_nan_3c./rms_bin_csf;

    abs_err_nan_4c = abs_err_4c(:);
    abs_err_nan_4c = abs_err_nan_4c(~nan_idx);
    rel_err_s3_4c_csf = 100*abs_err_nan_4c./rms_bin_csf;

    abs_err_nan_5c = abs_err_5c(:);
    abs_err_nan_5c = abs_err_nan_5c(~nan_idx);
    rel_err_s3_5c_csf = 100*abs_err_nan_5c./rms_bin_csf;

    save rel_err_s3_3c_csf rel_err_s3_3c_csf
    save rel_err_s3_4c_csf rel_err_s3_4c_csf
    save rel_err_s3_5c_csf rel_err_s3_5c_csf
    
elseif s==3
    abs_err_nan_3c = abs_err_3c(:);
    abs_err_nan_3c = abs_err_nan_3c(~nan_idx);
    rel_err_s4_3c_csf = 100*abs_err_nan_3c./rms_bin_csf;

    abs_err_nan_4c = abs_err_4c(:);
    abs_err_nan_4c = abs_err_nan_4c(~nan_idx);
    rel_err_s4_4c_csf = 100*abs_err_nan_4c./rms_bin_csf;

    abs_err_nan_5c = abs_err_5c(:);
    abs_err_nan_5c = abs_err_nan_5c(~nan_idx);
    rel_err_s4_5c_csf = 100*abs_err_nan_5c./rms_bin_csf;

    save rel_err_s4_3c_csf rel_err_s4_3c_csf
    save rel_err_s4_4c_csf rel_err_s4_4c_csf
    save rel_err_s4_5c_csf rel_err_s4_5c_csf
end


%% gray
if s==1

    abs_err_nan_3c = abs_err_3c(:);
    abs_err_nan_3c = abs_err_nan_3c(~nan_idx);
    rel_err_s0_3c_gray = 100*abs_err_nan_3c./rms_bin_gray;

    abs_err_nan_4c = abs_err_4c(:);
    abs_err_nan_4c = abs_err_nan_4c(~nan_idx);
    rel_err_s0_4c_gray = 100*abs_err_nan_4c./rms_bin_gray;

    abs_err_nan_5c = abs_err_5c(:);
    abs_err_nan_5c = abs_err_nan_5c(~nan_idx);
    rel_err_s0_5c_gray = 100*abs_err_nan_5c./rms_bin_gray;

    save rel_err_s0_3c_gray rel_err_s0_3c_gray
    save rel_err_s0_4c_gray rel_err_s0_4c_gray
    save rel_err_s0_5c_gray rel_err_s0_5c_gray

elseif s==2
    abs_err_nan_3c = abs_err_3c(:);
    abs_err_nan_3c = abs_err_nan_3c(~nan_idx);
    rel_err_s3_3c_gray = 100*abs_err_nan_3c./rms_bin_gray;

    abs_err_nan_4c = abs_err_4c(:);
    abs_err_nan_4c = abs_err_nan_4c(~nan_idx);
    rel_err_s3_4c_gray = 100*abs_err_nan_4c./rms_bin_gray;

    abs_err_nan_5c = abs_err_5c(:);
    abs_err_nan_5c = abs_err_nan_5c(~nan_idx);
    rel_err_s3_5c_gray = 100*abs_err_nan_5c./rms_bin_gray;

    save rel_err_s3_3c_gray rel_err_s3_3c_gray
    save rel_err_s3_4c_gray rel_err_s3_4c_gray
    save rel_err_s3_5c_gray rel_err_s3_5c_gray
    
elseif s==3
    abs_err_nan_3c = abs_err_3c(:);
    abs_err_nan_3c = abs_err_nan_3c(~nan_idx);
    rel_err_s4_3c_gray = 100*abs_err_nan_3c./rms_bin_gray;

    abs_err_nan_4c = abs_err_4c(:);
    abs_err_nan_4c = abs_err_nan_4c(~nan_idx);
    rel_err_s4_4c_gray = 100*abs_err_nan_4c./rms_bin_gray;

    abs_err_nan_5c = abs_err_5c(:);
    abs_err_nan_5c = abs_err_nan_5c(~nan_idx);
    rel_err_s4_5c_gray = 100*abs_err_nan_5c./rms_bin_gray;

    save rel_err_s4_3c_gray rel_err_s4_3c_gray
    save rel_err_s4_4c_gray rel_err_s4_4c_gray
    save rel_err_s4_5c_gray rel_err_s4_5c_gray
end

%% white
if s==1

    abs_err_nan_3c = abs_err_3c(:);
    abs_err_nan_3c = abs_err_nan_3c(~nan_idx);
    rel_err_s0_3c_white = 100*abs_err_nan_3c./rms_bin_white;

    abs_err_nan_4c = abs_err_4c(:);
    abs_err_nan_4c = abs_err_nan_4c(~nan_idx);
    rel_err_s0_4c_white = 100*abs_err_nan_4c./rms_bin_white;

    abs_err_nan_5c = abs_err_5c(:);
    abs_err_nan_5c = abs_err_nan_5c(~nan_idx);
    rel_err_s0_5c_white = 100*abs_err_nan_5c./rms_bin_white;

    save rel_err_s0_3c_white rel_err_s0_3c_white
    save rel_err_s0_4c_white rel_err_s0_4c_white
    save rel_err_s0_5c_white rel_err_s0_5c_white

elseif s==2
    abs_err_nan_3c = abs_err_3c(:);
    abs_err_nan_3c = abs_err_nan_3c(~nan_idx);
    rel_err_s3_3c_white = 100*abs_err_nan_3c./rms_bin_white;

    abs_err_nan_4c = abs_err_4c(:);
    abs_err_nan_4c = abs_err_nan_4c(~nan_idx);
    rel_err_s3_4c_white = 100*abs_err_nan_4c./rms_bin_white;

    abs_err_nan_5c = abs_err_5c(:);
    abs_err_nan_5c = abs_err_nan_5c(~nan_idx);
    rel_err_s3_5c_white = 100*abs_err_nan_5c./rms_bin_white;

    save rel_err_s3_3c_white rel_err_s3_3c_white
    save rel_err_s3_4c_white rel_err_s3_4c_white
    save rel_err_s3_5c_white rel_err_s3_5c_white
    
elseif s==3
    abs_err_nan_3c = abs_err_3c(:);
    abs_err_nan_3c = abs_err_nan_3c(~nan_idx);
    rel_err_s4_3c_white = 100*abs_err_nan_3c./rms_bin_white;

    abs_err_nan_4c = abs_err_4c(:);
    abs_err_nan_4c = abs_err_nan_4c(~nan_idx);
    rel_err_s4_4c_white = 100*abs_err_nan_4c./rms_bin_white;

    abs_err_nan_5c = abs_err_5c(:);
    abs_err_nan_5c = abs_err_nan_5c(~nan_idx);
    rel_err_s4_5c_white = 100*abs_err_nan_5c./rms_bin_white;

    save rel_err_s4_3c_white rel_err_s4_3c_white
    save rel_err_s4_4c_white rel_err_s4_4c_white
    save rel_err_s4_5c_white rel_err_s4_5c_white
end

%% dist
if s==1
    abs_err_nan_3c = abs_err_3c(:);
    abs_err_nan_3c = abs_err_nan_3c(~nan_idx);
    rel_err_s0_3c_dist = 100*abs_err_nan_3c./rms_bin;

    abs_err_nan_4c = abs_err_4c(:);
    abs_err_nan_4c = abs_err_nan_4c(~nan_idx);
    rel_err_s0_4c_dist = 100*abs_err_nan_4c./rms_bin;

    abs_err_nan_5c = abs_err_5c(:);
    abs_err_nan_5c = abs_err_nan_5c(~nan_idx);
    rel_err_s0_5c_dist = 100*abs_err_nan_5c./rms_bin;
    
    save rel_err_s0_3c_dist rel_err_s0_3c_dist
    save rel_err_s0_4c_dist rel_err_s0_4c_dist
    save rel_err_s0_5c_dist rel_err_s0_5c_dist
elseif s==2
        
    abs_err_nan_3c = abs_err_3c(:);
    abs_err_nan_3c = abs_err_nan_3c(~nan_idx);
    rel_err_s3_3c_dist = 100*abs_err_nan_3c./rms_bin;

    abs_err_nan_4c = abs_err_4c(:);
    abs_err_nan_4c = abs_err_nan_4c(~nan_idx);
    rel_err_s3_4c_dist = 100*abs_err_nan_4c./rms_bin;

    abs_err_nan_5c = abs_err_5c(:);
    abs_err_nan_5c = abs_err_nan_5c(~nan_idx);
    rel_err_s3_5c_dist = 100*abs_err_nan_5c./rms_bin;
    
    save rel_err_s3_3c_dist rel_err_s3_3c_dist
    save rel_err_s3_4c_dist rel_err_s3_4c_dist
    save rel_err_s3_5c_dist rel_err_s3_5c_dist
elseif s==3
        
    abs_err_nan_3c = abs_err_3c(:);
    abs_err_nan_3c = abs_err_nan_3c(~nan_idx);
    rel_err_s4_3c_dist = 100*abs_err_nan_3c./rms_bin;

    abs_err_nan_4c = abs_err_4c(:);
    abs_err_nan_4c = abs_err_nan_4c(~nan_idx);
    rel_err_s4_4c_dist = 100*abs_err_nan_4c./rms_bin;

    abs_err_nan_5c = abs_err_5c(:);
    abs_err_nan_5c = abs_err_nan_5c(~nan_idx);
    rel_err_s4_5c_dist = 100*abs_err_nan_5c./rms_bin;
    
    save rel_err_s4_3c_dist rel_err_s4_3c_dist
    save rel_err_s4_4c_dist rel_err_s4_4c_dist
    save rel_err_s4_5c_dist rel_err_s4_5c_dist
    
end

end

end
