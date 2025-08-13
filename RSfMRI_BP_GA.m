function RSfMRI_BP_GA(varargin)
% Input Format 1: SPM12_Preprocess_TMUH(EPIFileDir)  
%Default: debug mode = 'off'
% addpath('D:\techni\fromYTL')
EPIFileDir = varargin{1};
addpath('L:\SPM_scripts')

cd(EPIFileDir)
filetest = cellstr(ls('FuncConn.mat'));
% if isempty(filetest{1})
% dcm = cellstr(ls('*.dcm'));
% info = dicominfo(dcm{1});
% TR = info.RepetitionTime/1000;
fMRI = MRIread('fMRI_4D.nii');
if size(fMRI.vol,4) > 200
    TR = 0.392;
else
    TR = 2;
end
% fMRI.vol = fMRI.vol(:,:,:,11:end);


% scrubbing temporal mask
rpFile = cellstr(ls('rp*.txt'));
rp = load(rpFile{1},'ascii');
% rp = rp(11:end,:);
diff_rp = [zeros(1,6); diff(rp)];
diff_rp2 = [diff(rp); zeros(1,6)];
diff_rp(abs(diff_rp)>=0.1 | abs(diff_rp2)>=0.1) = 1;
% diff_rp(abs(rp)>=0.5 | abs(diff_rp)>=0.3) = 0;
diff_rp(diff_rp~=1) = 0;
TemporalMask = ~logical(sum(diff_rp,2));
if sum(sum(~TemporalMask))>size(fMRI.vol,4)/7
    diff_rp = [zeros(1,6); diff(rp)];
    diff_rp2 = [diff(rp); zeros(1,6)];
    diff_rp(abs(diff_rp)>=0.15) = 1;
    diff_rp(diff_rp~=1) = 0;
    TemporalMask = ~logical(sum(diff_rp,2));
end
if sum(sum(~TemporalMask))>size(fMRI.vol,4)/7
    diff_rp = [zeros(1,6); diff(rp)];
    diff_rp2 = [diff(rp); zeros(1,6)];
    diff_rp(abs(diff_rp)>=0.2) = 1;
    diff_rp(diff_rp~=1) = 0;
    TemporalMask = ~logical(sum(diff_rp,2));
end


% fMRI.vol(:,:,:,end+1:2*end) = fMRI.vol(:,:,:,end:-1:1);
BrainMask = MRIread('L:\atlas\resliced_atlas\rmask.nii');
ROIMask = MRIread('L:\atlas\resliced_atlas\rstructures.nii');
WMMask = MRIread('L:\atlas\resliced_atlas\rWMMask.nii');
CSFMask = MRIread('L:\atlas\resliced_atlas\rCSFMask.nii');
WMMask = logical(WMMask.vol);
WMMask = reshape(WMMask,1,[]);
CSFMask = logical(CSFMask.vol);
CSFMask = reshape(CSFMask,1,[]);

BrainMask.vol(mean(fMRI.vol,4)<5)=0; % intrinsic mask
MaskData = logical(BrainMask.vol);
MaskDataOneDim=reshape(MaskData,1,[]);

if nargin>1
    LowCutoff = varargin{2};
    HighCutoff = varargin{3};
else
    LowCutoff = 0.01;
    HighCutoff = 0.08;
end

% % resample to TR = 2
% epi=reshape(fMRI.vol,[],size(fMRI.vol,4))';
% epi=epi(:,find(MaskDataOneDim));
% if round(TR-2) >0.5
%     [p, q] = rat(TR / 2);
%     epi = resample(epi,p,q);
%     TR = 2;    
% end
% 
% % Get the frequency index
% sampleFreq 	 = 1/TR;
% sampleLength = size(fMRI.vol,4);
% % paddedLength = 2^nextpow2(sampleLength); %2^nextpow2(sampleLength);
% % if paddedLength<=160
% %     paddedLength =160;
% % end
epi=reshape(fMRI.vol,[],size(fMRI.vol,4))';

% scrubbing
if ~all(TemporalMask)
        fprintf('\n\t Scrubbing...');
        epi = epi(find(TemporalMask),:); %'cut'
        xi=1:length(TemporalMask);
        x=xi(find(TemporalMask));
        epi = interp1(x,epi,xi,'linear','extrap');
        sampleLength = size(epi,1);
end

% resample to TR = 2
sampleFreq 	 = 1/TR;
if TR < 2
    [p, q] = rat(TR / 2);
    epi = resample(epi,p,q);
    TR = 2;   
    sampleFreq 	 = 1/TR;
    sampleLength = size(epi,1);
%     paddedLength = 2^nextpow2(sampleLength); %2^nextpow2(sampleLength);
end

WM_sig = epi(:,find(WMMask));
CSF_sig = epi(:,find(CSFMask));
WB_sig = epi(:,find(MaskDataOneDim));
BG_sig = epi(:,find(~MaskDataOneDim));
spatial_SNR = mean(WB_sig, 'all') / std(BG_sig, 0, 'all');
mean_ts = nanmean(WB_sig, 1);    % 1 × voxel
std_ts  = nanstd(WB_sig, 0, 1);  % 1 × voxel
% tSNR for each voxel
tSNR_voxels = mean_ts ./ std_ts;  % 1 × voxel

% 可選：計算整腦 tSNR 平均值
mean_tSNR = mean(tSNR_voxels, 'omitnan');

fprintf('Spatial SNR = %.3f; temporal SNR = %.3f\n', spatial_SNR,mean_tSNR);

fprintf('Regressing out nuisance signal ... \n');
cov = [nanmean(WM_sig,2) nanmean(CSF_sig,2)]; %figure;plot(cov);
beta = inv(cov'*cov)*cov'*epi;
epi2 = epi - (cov*beta);

% Detrend before fft as did in the previous alff.m
% epi=detrend(epi);
% epi = [epi;zeros(paddedLength -sampleLength,size(epi,2))]; %padded with zero
fprintf('Applying band-pass filter ...\n');
epi3=epi2(:,find(MaskDataOneDim));
epi3=bandpass(epi3,[LowCutoff HighCutoff],sampleFreq);
epi(:,find(MaskDataOneDim)) = epi3;
epi3 = epi;


% Get the 3D brain back
epi = reshape(epi2',size(fMRI.vol,1), size(fMRI.vol,2), size(fMRI.vol,3), []);

cd(EPIFileDir)
BrainMask.vol = epi;
MRIwrite(BrainMask,'BP_fMRI_4D.nii','float');
% fprintf(['File saved :' EPIFileDir]);

epi = reshape(epi3',size(fMRI.vol,1), size(fMRI.vol,2), size(fMRI.vol,3), []);

cd(EPIFileDir)
BrainMask.vol = epi;
MRIwrite(BrainMask,'NBP_fMRI_4D.nii','float');
% fprintf(['File saved :' EPIFileDir]);

%% functional connectome
ROI_r = reshape(ROIMask.vol,[],1);
epi_r = reshape(epi,length(ROI_r),[]);
for ii = 1:max(ROI_r)
    roi = logical(ROI_r==ii);
    fMRI_Sig(ii,:) = nanmedian(epi_r(roi,:));    
end
CorrMat = corrcoef(fMRI_Sig');
save('FuncConn.mat','fMRI_Sig','CorrMat','spatial_SNR','mean_tSNR');
% end
%% Graph Metrics
% load FuncConn.mat;
% CorrMat(CorrMat>0.99999) = 0;
% CorrMat = atanh(CorrMat) ;
% CorrMat(48:85,:) = [];
% CorrMat(:,48:85) = [];
% 
% 
% cnt = 0;
% for qq = 0.95:-0.05:0.05
%     cnt = cnt+1;
%     sCorrMat = squareform(CorrMat);
%     Qval = quantile(sCorrMat,qq);
%     sCorrMat(sCorrMat>=Qval)=100;
% %     [h p ci t] = ttest(sCorrMat,0,"Alpha",0.05,"Tail","left");
% %     sCorrMat(sCorrMat>=ci(1))=100;
%     sCorrMat(sCorrMat~=100)=0;
%     sCorrMat = squareform(sCorrMat)/100;
%     
%     [L,EGlob,CClosed,ELocClosed,COpen,ELocOpen] = graphProperties(sCorrMat);
%     n = size(sCorrMat,1);  % number of nodes
%     k = sum(sCorrMat);  % degree distribution of undirected network
%     K = mean(k); % mean degree of network
% 
%     [expectedC,expectedL] = ER_Expected_L_C(K,n);  % L_rand and C_rand
%     [S_ws,C_ws,L] = small_world_ness(sCorrMat,expectedL,expectedC,1);  % Using WS clustering coefficient
%     [S_trans,C_trans,L] = small_world_ness(sCorrMat,expectedL,expectedC,2);  %  Using transitive clustering coefficient
%     GlobalMat(cnt,:) = [L,EGlob,CClosed,ELocClosed,COpen,ELocOpen,S_ws,C_ws,S_trans,C_trans];
% end  
% 
% G = graph(sCorrMat);
% n = numnodes(G);
% D = 1./distances(G);
% D(1:n+1:end) = 0; % Set diagonal to zero
% P = sum(D, 'all') / n / (n-1);
% c = zeros(n, 1);
% for i=1:n
%     Gi = rmnode(G, i);
%     D = 1./distances(Gi);
%     D(1:n:end) = 0; % Set diagonal to zero
%     Pi = sum(D, 'all') / (n-1) / (n-2);
%     c(i) = (P - Pi) / P;
% end
% EC = centrality(G,'eigenvector','Importance',G.Edges.Weight)';
% DC = centrality(G,'degree','Importance',G.Edges.Weight)'/49;
% 
% save('FuncConn_GlobalMat.mat','GlobalMat','c','EC','DC');
end
