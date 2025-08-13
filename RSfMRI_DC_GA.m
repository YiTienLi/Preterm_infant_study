function RSfMRI_DC_GA(varargin)
% Input Format 1: SPM12_Preprocess_TMUH(EPIFileDir)  
%Default: debug mode = 'off'
% addpath('D:\techni\fromYTL')
global DC
EPIFileDir = varargin{1};
addpath(genpath('D:\SPM_scripts'))

cd(EPIFileDir)
% dcm = cellstr(ls('*.dcm'));
% info = dicominfo(dcm{1});
% TR = info.RepetitionTime/1000;
fMRI = MRIread('fMRI_4D.nii');
if size(fMRI.vol,4)>1000
    TR = 0.392;
else
    TR = 2;
end
% dcm = cellstr(ls('*.dcm'));
% info = dicominfo(dcm{1});
% if isfield(info,'RepetitionTime')
%     TR = info.RepetitionTime/1000;
% else
%     TR = floor(info.AcquisitionDuration/size(fMRI.vol,4));
% end
% if TR >= 5
%     TR = 3;
% end
fMRI.vol = fMRI.vol(:,:,:,11:end);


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
TemporalMask = TemporalMask(11:end,:);

% fMRI.vol(:,:,:,end+1:2*end) = fMRI.vol(:,:,:,end:-1:1);
BrainMask = MRIread('L:\atlas\resliced_atlas\rmask.nii');
% ROIMask = MRIread('L:\atlas\resliced_atlas\rstructures.nii');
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

% resample to TR = 2
epi=reshape(fMRI.vol,[],size(fMRI.vol,4))';
epi=epi(:,find(MaskDataOneDim));
if round(TR)-2 >0.5
    epi = resample(epi,TR,2);
    TR = 2;    
end

% Get the frequency index
sampleFreq 	 = 1/TR;
sampleLength = size(fMRI.vol,4);
paddedLength = 2^nextpow2(sampleLength); %2^nextpow2(sampleLength);
if paddedLength<=160
    paddedLength =160;
end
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

% % resample to TR = 3
if round(TR)-2 >0.5
    epi = resample(epi,TR,3);
    TR = 2;   
    sampleFreq 	 = 1/TR;
    sampleLength = size(epi,1);
    paddedLength = 2^nextpow2(sampleLength); %2^nextpow2(sampleLength);
end



% Detrend before fft as did in the previous alff.m
epi=detrend(epi);
epi = [epi;zeros(paddedLength -sampleLength,size(epi,2))]; %padded with zero
fprintf('Applying band-pass filter ...\n');
epi2=epi(:,find(MaskDataOneDim));
epi2=bandpass(epi2,[LowCutoff HighCutoff],sampleFreq);
epi(:,find(MaskDataOneDim)) = epi2;

% modify series length
sl = 140;
if size(epi,1) >= sl
    epi = epi(1:sl,:);
elseif size(epi,1) < sl
%     epi(end+1:sl,:) = epi(end:sl-end,:);
    epi = [epi;epi(1:sl-size(epi,1),:)];
end

WM_sig = epi(:,find(WMMask));
CSF_sig = epi(:,find(CSFMask));

epi=epi(:,find(MaskDataOneDim));
epi(isnan(epi))=0;
fprintf('Regressing out nuisance signal ... \n');
cov = [nanmean(WM_sig,2) nanmean(CSF_sig,2)]; %figure;plot(cov);
beta = inv(cov'*cov)*cov'*epi;
epi = epi - (cov*beta);
tic;
fprintf('Calculating CC ...\n');

DC = corrcoef(epi);
%  h= waitbar(0,'Seg');tic;
% DC = zeros(size(epi,2),size(epi,2));
% for ii=1:size(epi,2)
%     waitbar(ii/size(epi,2),h,sprintf('No. %05d in %d, %0.2f mins',ii,size(epi,2),toc/60));
%     for jj = ii+1:size(epi,2)
%         temp=corrcoef(epi(:,ii),epi(:,jj));
%         DC(1,jj) = temp(1,2);
%     end
%     DC(DC==0)=nan;
%     DC(DC==1)=nan;
%     DC_2D(1,ii) = nanmean(DC);
% end
% close(h);
% DC(DC==0)=nan;
% DC(DC==1)=nan;
DC_2D = mean(DC,2);
DC(DC<0.25) = 0;
DC(isnan(DC)) = 0;
% DC_cnt = sum(DC,2)/size(DC,1);
G = graph(DC);
DC_cnt = centrality(G,'degree','Importance',G.Edges.Weight)'/size(DC,1);
EC_cnt = centrality(G,'eigenvector','Importance',G.Edges.Weight)';

% Get the 3D brain back
DCBrain = nan(size(MaskDataOneDim));
DCBrain(1,find(MaskDataOneDim)) = DC_2D;
DCBrain = reshape(DCBrain,size(fMRI.vol,1), size(fMRI.vol,2), size(fMRI.vol,3));

cd(EPIFileDir)
filetest = cellstr(ls('DCcnt*.nii'));
% if isempty(filetest{1})
    BrainMask.vol = DCBrain;
    MRIwrite(BrainMask,['DCavg_' strrep(num2str(LowCutoff),'.','') '_' strrep(num2str(HighCutoff),'.','') '.nii'],'float');

    DCBrain = nan(size(MaskDataOneDim));
    DCBrain(1,find(MaskDataOneDim)) = DC_cnt;
    DCBrain = reshape(DCBrain,size(fMRI.vol,1), size(fMRI.vol,2), size(fMRI.vol,3));

    BrainMask.vol = DCBrain;
    MRIwrite(BrainMask,['DCcnt_' strrep(num2str(LowCutoff),'.','') '_' strrep(num2str(HighCutoff),'.','') '.nii'],'float');

    DCBrain = nan(size(MaskDataOneDim));
    DCBrain(1,find(MaskDataOneDim)) = EC_cnt;
    DCBrain = reshape(DCBrain,size(fMRI.vol,1), size(fMRI.vol,2), size(fMRI.vol,3));

    BrainMask.vol = DCBrain;
    MRIwrite(BrainMask,['ECcnt_' strrep(num2str(LowCutoff),'.','') '_' strrep(num2str(HighCutoff),'.','') '.nii'],'float');
% end
%% computing global graph metrics
DC(DC~=0)=1;
% [Len,EGlob,CClosed,ELocClosed,COpen,ELocOpen] = graphProperties(DC);
% fprintf('Finish Global Graph Metrics Calculation, elasped time = %0.2f mins \n',toc/60);

%% computing small-world-ness using the analytical approximations for the E-R graph
% get its basic properties
n = size(DC,1);  % number of nodes
k = sum(DC);  % degree distribution of undirected network
K = mean(k); % mean degree of network

[expectedC,expectedL] = ER_Expected_L_C(K,n);  % L_rand and C_rand
[S_ws,C_ws,L] = small_world_ness(DC,expectedL,expectedC,1);  % Using WS clustering coefficient
[S_trans,C_trans,L2] = small_world_ness(DC,expectedL,expectedC,2);  %  Using transitive clustering coefficient
fprintf('Finish Small Worldness Calculation, elasped time = %0.2f mins \n',toc/60);

save GlobalGraph_Mat.mat L L2 C_ws S_ws C_trans S_trans
end
