import React, { useState, useEffect } from 'react';
import Select from 'react-select';
import { baseballApi } from '../services/api';
import type { BaseballPlayerData, Player, YearlyRecord } from '../types';
import './BaseballPage.css';

// 集計用関数
type StatValue = number | string | undefined;
const sumStats = (
  records: { stats: Record<string, StatValue> }[],
  keys: string[]
): Record<string, StatValue> => {
  const result: Record<string, StatValue> = {};
  keys.forEach((key) => {
    result[key] = records.reduce((sum, rec) => sum + (Number(rec.stats[key]) || 0), 0);
  });
  return result;
};

const BaseballPage: React.FC = (): React.JSX.Element => {
  const [data, setData] = useState<BaseballPlayerData | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [selectedLeague, setSelectedLeague] = useState<string>('all');
  const [searchTerm, setSearchTerm] = useState('');
  const [sortKey, setSortKey] = useState<'name' | 'home_runs' | 'era'>('name');
  const [sortOrder, setSortOrder] = useState<'asc' | 'desc'>('desc');
  const [periodType, setPeriodType] = useState<'all' | 'annual'>('annual');
  const [expanded, setExpanded] = useState<Record<string, boolean>>({});

  useEffect(() => {
    const fetchData = async () => {
      try {
        setLoading(true);
        const baseballData = await baseballApi.getBaseballData();
        setData(baseballData);
      } catch (err) {
        setError('データの取得に失敗しました');
        console.error('Error fetching baseball data:', err);
      } finally {
        setLoading(false);
      }
    };
    fetchData();
  }, []);

  // プルダウン用オプション
  const leagueOptions = [
    { value: 'all', label: 'すべて' },
    { value: 'MLB', label: 'MLB' },
    { value: 'NPB', label: 'NPB' },
  ];
  const sortKeyOptions = [
    { value: 'name', label: '名前順' },
    { value: 'home_runs', label: '本塁打数順' },
    { value: 'era', label: '防御率順' },
  ];
  const sortOrderOptions = [
    { value: 'desc', label: '降順' },
    { value: 'asc', label: '昇順' },
  ];
  const periodTypeOptions = [
    { value: 'annual', label: '年度ごと' },
    { value: 'all', label: '全期間合算' },
  ];

  // 年度ごと or 全期間で表示するデータを作成
  let displayList:
    | { player: Player; record: YearlyRecord }[]
    | { player: Player; sum: Record<string, StatValue>; era: number; records: YearlyRecord[] }[] =
    [];
  if (data) {
    if (periodType === 'annual') {
      // 年度ごと: 各年度ごとにカードを作成
      displayList = data.yearly_records
        .filter((record) => {
          const player = data.players.find((p) => p.id === record.player_id);
          if (!player) return false;
          if (selectedLeague !== 'all' && player.sport?.code !== selectedLeague) return false;
          if (!player.name.toLowerCase().includes(searchTerm.toLowerCase())) return false;
          // フィルタ: 防御率→投球回1以上, 本塁打→打席数1以上
          if (
            sortKey === 'era' &&
            (!record.stats['innings_pitched'] || Number(record.stats['innings_pitched']) < 1)
          )
            return false;
          if (
            sortKey === 'home_runs' &&
            (!record.stats['at_bats'] || Number(record.stats['at_bats']) < 1)
          )
            return false;
          return true;
        })
        .map((record) => {
          const player = data.players.find((p) => p.id === record.player_id)!;
          return { player, record };
        });
      // ソート
      displayList.sort((a, b) => {
        if (sortKey === 'name') {
          return a.player.name.localeCompare(b.player.name) * (sortOrder === 'asc' ? 1 : -1);
        } else {
          const aValue = Number(a.record.stats[sortKey]) || (sortKey === 'era' ? 9999 : 0);
          const bValue = Number(b.record.stats[sortKey]) || (sortKey === 'era' ? 9999 : 0);
          return (bValue - aValue) * (sortOrder === 'desc' ? 1 : -1);
        }
      });
    } else {
      // 全期間: 各選手の全年度合算
      displayList = data.players
        .filter((player) => {
          if (selectedLeague !== 'all' && player.sport?.code !== selectedLeague) return false;
          if (!player.name.toLowerCase().includes(searchTerm.toLowerCase())) return false;
          // 合算値でフィルタ
          const records = data.yearly_records.filter((r) => r.player_id === player.id);
          const sum = sumStats(records, ['home_runs', 'era', 'at_bats', 'innings_pitched']);
          if (sortKey === 'era' && (!sum['innings_pitched'] || Number(sum['innings_pitched']) < 1))
            return false;
          if (sortKey === 'home_runs' && (!sum['at_bats'] || Number(sum['at_bats']) < 1))
            return false;
          return true;
        })
        .map((player) => {
          const records = data.yearly_records.filter((r) => r.player_id === player.id);
          const sum = sumStats(records, ['home_runs', 'era', 'at_bats', 'innings_pitched']);
          // ERAは合算値から再計算
          let era = 9999;
          if (
            sum['innings_pitched'] &&
            Number(sum['innings_pitched']) > 0 &&
            sum['earned_runs'] !== undefined
          ) {
            const totalER = records.reduce(
              (acc, r) => acc + (Number(r.stats['earned_runs']) || 0),
              0
            );
            era = Number(((totalER * 9) / Number(sum['innings_pitched'])).toFixed(2));
          }
          return {
            player,
            sum,
            era,
            records,
          };
        });
      // ソート
      displayList.sort((a, b) => {
        if (sortKey === 'name') {
          return a.player.name.localeCompare(b.player.name) * (sortOrder === 'asc' ? 1 : -1);
        } else if (sortKey === 'era') {
          return (a.era - b.era) * (sortOrder === 'asc' ? 1 : -1);
        } else {
          const aValue = Number(a.sum[sortKey]) || 0;
          const bValue = Number(b.sum[sortKey]) || 0;
          return (bValue - aValue) * (sortOrder === 'desc' ? 1 : -1);
        }
      });
    }
  }

  const toggleExpand = (identifier: string) => {
    setExpanded((prev) => ({ ...prev, [identifier]: !prev[identifier] }));
  };

  const getStatLabel = (stat: string): string => {
    const labels: Record<string, string> = {
      at_bats: '打数',
      hits: '安打',
      runs: '得点',
      rbis: '打点',
      home_runs: '本塁打',
      stolen_bases: '盗塁',
      walks: '四球',
      strikeouts: '三振',
      innings_pitched: '投球回',
      hits_allowed: '被安打',
      runs_allowed: '失点',
      earned_runs: '自責点',
      wins: '勝利',
      losses: '敗戦',
      era: '防御率',
      whip: 'WHIP',
    };
    return labels[stat] || stat;
  };

  const renderStats = (stats: Record<string, StatValue>) => {
    const battingStats = [
      'at_bats',
      'hits',
      'runs',
      'rbis',
      'home_runs',
      'stolen_bases',
      'walks',
      'strikeouts',
    ];
    const pitchingStats = [
      'innings_pitched',
      'hits_allowed',
      'runs_allowed',
      'earned_runs',
      'walks',
      'strikeouts',
      'wins',
      'losses',
      'era',
      'whip',
    ];
    const batting = battingStats.filter((stat) => stats[stat] !== undefined);
    const pitching = pitchingStats.filter((stat) => stats[stat] !== undefined);
    return (
      <div className="stats-container">
        {batting.length > 0 && (
          <div className="stat-section">
            <h4>打撃成績</h4>
            <div className="stats-grid">
              {batting.map((stat) => (
                <div key={stat} className="stat-item">
                  <span className="stat-label">{getStatLabel(stat)}:</span>
                  <span className="stat-value">{stats[stat]}</span>
                </div>
              ))}
            </div>
          </div>
        )}
        {pitching.length > 0 && (
          <div className="stat-section">
            <h4>投球成績</h4>
            <div className="stats-grid">
              {pitching.map((stat) => (
                <div key={stat} className="stat-item">
                  <span className="stat-label">{getStatLabel(stat)}:</span>
                  <span className="stat-value">{stats[stat]}</span>
                </div>
              ))}
            </div>
          </div>
        )}
      </div>
    );
  };

  // 年度ごとモードのカード
  const renderAnnualCard = (item: { player: Player; record: YearlyRecord }) => {
    const { player, record } = item;
    const identifier = `${player.player_identifier || player.id}_${record.year}`;
    const isCrossLeague = false; // 年度ごと表示では不要
    const isDualPosition = player.position.includes('/') || player.position.includes('P/DH');
    return (
      <div
        key={identifier}
        className={`player-card ${isCrossLeague ? 'cross-league' : ''} ${isDualPosition ? 'dual-position' : ''}`}
        role="article"
      >
        <div className="player-header">
          <h3 className="player-name">{player.name}</h3>
          <div className="player-badges">
            {isDualPosition && <span className="badge dual-position-badge">二刀流</span>}
          </div>
        </div>
        <div className="player-info">
          <div className="info-row">
            <span className="label">ポジション:</span>
            <span className="value">{player.position}</span>
          </div>
          <div className="info-row">
            <span className="label">生年月日:</span>
            <span className="value">{new Date(player.birth_date).toLocaleDateString('ja-JP')}</span>
          </div>
          {player.height && (
            <div className="info-row">
              <span className="label">身長:</span>
              <span className="value">{player.height}cm</span>
            </div>
          )}
          {player.weight && (
            <div className="info-row">
              <span className="label">体重:</span>
              <span className="value">{player.weight}kg</span>
            </div>
          )}
        </div>
        <div className="league-info">
          <div className="league-section">
            <h4 className="league-title">{player.sport?.name}</h4>
            {player.current_team && (
              <div className="team-info">
                <span className="team-name">{player.current_team.name}</span>
                <span className="team-conference">({player.current_team.conference})</span>
              </div>
            )}
          </div>
        </div>
        <div className="recent-stats">
          <h4>{record.year}年 成績</h4>
          {renderStats(record.stats)}
        </div>
      </div>
    );
  };

  // 全期間モードのカード
  const renderAllCard = (item: {
    player: Player;
    sum: Record<string, StatValue>;
    era: number;
    records: YearlyRecord[];
  }) => {
    const { player, sum, era, records } = item;
    const identifier = player.player_identifier || `single_${player.id}`;
    const isCrossLeague = false;
    const isDualPosition = player.position.includes('/') || player.position.includes('P/DH');
    const isExpanded = expanded[identifier];
    console.log('identifier', identifier, 'isExpanded', isExpanded);
    if (isExpanded) console.log('YEARLY RECORDS:', records);
    return (
      <div
        key={identifier}
        className={`player-card ${isCrossLeague ? 'cross-league' : ''} ${isDualPosition ? 'dual-position' : ''}`}
        role="article"
      >
        <div className="player-header">
          <h3 className="player-name">{player.name}</h3>
          <div className="player-badges">
            {isDualPosition && <span className="badge dual-position-badge">二刀流</span>}
          </div>
        </div>
        <div className="player-info">
          <div className="info-row">
            <span className="label">ポジション:</span>
            <span className="value">{player.position}</span>
          </div>
          <div className="info-row">
            <span className="label">生年月日:</span>
            <span className="value">{new Date(player.birth_date).toLocaleDateString('ja-JP')}</span>
          </div>
          {player.height && (
            <div className="info-row">
              <span className="label">身長:</span>
              <span className="value">{player.height}cm</span>
            </div>
          )}
          {player.weight && (
            <div className="info-row">
              <span className="label">体重:</span>
              <span className="value">{player.weight}kg</span>
            </div>
          )}
        </div>
        <div className="league-info">
          <div className="league-section">
            <h4 className="league-title">{player.sport?.name}</h4>
            {player.current_team && (
              <div className="team-info">
                <span className="team-name">{player.current_team.name}</span>
                <span className="team-conference">({player.current_team.conference})</span>
              </div>
            )}
          </div>
        </div>
        <div className="recent-stats">
          <h4>全期間合算成績</h4>
          {sortKey === 'era' ? (
            <div className="stats-container">
              <div className="stat-section">
                <div className="stats-grid">
                  <div className="stat-item">
                    <span className="stat-label">防御率:</span>
                    <span className="stat-value">{era}</span>
                  </div>
                  <div className="stat-item">
                    <span className="stat-label">投球回:</span>
                    <span className="stat-value">{sum['innings_pitched']}</span>
                  </div>
                </div>
              </div>
            </div>
          ) : (
            renderStats(sum)
          )}
          <button className="expand-btn" onClick={() => toggleExpand(identifier)}>
            {isExpanded ? '年度別成績を折りたたむ' : '年度別成績を表示'}
          </button>
          {isExpanded && (
            <div className="yearly-records-list">
              {Array.isArray(records) &&
                records.map((rec: YearlyRecord) => (
                  <div key={rec.year} className="yearly-record">
                    <h5>{rec.year}年</h5>
                    {renderStats(rec.stats)}
                  </div>
                ))}
            </div>
          )}
        </div>
      </div>
    );
  };

  if (loading) {
    return <div className="loading">データを読み込み中...</div>;
  }
  if (error) {
    return <div className="error">{error}</div>;
  }

  return (
    <div className="baseball-page">
      <div className="page-header">
        <h1>MLB & NPB 選手データベース</h1>
        <p>
          MLBとNPBの選手データを一覧で確認できます。複数リーグ所属選手や二刀流選手も表示されます。
        </p>
      </div>
      <div className="controls">
        <div className="filter-section">
          <label htmlFor="league-filter">リーグ:</label>
          <div style={{ minWidth: 120, zIndex: 10 }}>
            <Select
              inputId="league-filter"
              options={leagueOptions}
              value={leagueOptions.find((opt) => opt.value === selectedLeague)}
              onChange={(opt) => setSelectedLeague(opt ? (opt.value as string) : 'all')}
              isSearchable={false}
              styles={{ menu: (base) => ({ ...base, zIndex: 20 }) }}
            />
          </div>
        </div>
        <div className="search-section">
          <label htmlFor="player-search">選手名検索:</label>
          <input
            id="player-search"
            type="text"
            className="player-search-input"
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
            placeholder="選手名を入力..."
          />
        </div>
        <div className="sort-section" style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
          <label htmlFor="sort-key" style={{ marginRight: 4 }}>
            ソート:
          </label>
          <div style={{ minWidth: 140, zIndex: 10 }}>
            <Select
              inputId="sort-key"
              options={sortKeyOptions}
              value={sortKeyOptions.find((opt) => opt.value === sortKey)}
              onChange={(opt) =>
                setSortKey(opt ? (opt.value as 'name' | 'home_runs' | 'era') : 'name')
              }
              isSearchable={false}
              styles={{ menu: (base) => ({ ...base, zIndex: 20 }) }}
            />
          </div>
          <div style={{ minWidth: 90, zIndex: 10 }}>
            <Select
              inputId="sort-order"
              options={sortOrderOptions}
              value={sortOrderOptions.find((opt) => opt.value === sortOrder)}
              onChange={(opt) => setSortOrder(opt ? (opt.value as 'asc' | 'desc') : 'desc')}
              isSearchable={false}
              styles={{ menu: (base) => ({ ...base, zIndex: 20 }) }}
            />
          </div>
        </div>
        <div className="period-section">
          <label htmlFor="period-type">期間:</label>
          <div style={{ minWidth: 120, zIndex: 10 }}>
            <Select
              inputId="period-type"
              options={periodTypeOptions}
              value={periodTypeOptions.find((opt) => opt.value === periodType)}
              onChange={(opt) => setPeriodType(opt ? (opt.value as 'all' | 'annual') : 'annual')}
              isSearchable={false}
              styles={{ menu: (base) => ({ ...base, zIndex: 20 }) }}
            />
          </div>
        </div>
      </div>
      <div className="stats-summary">
        <div className="stat-item">
          <span className="stat-label">
            {periodType === 'annual' ? '年度別成績数' : 'ユニーク選手'}
          </span>
          <span className="stat-number">{displayList.length}</span>
        </div>
      </div>
      <div className="players-grid">
        {periodType === 'annual'
          ? (displayList as { player: Player; record: YearlyRecord }[]).map(renderAnnualCard)
          : (
              displayList as {
                player: Player;
                sum: Record<string, StatValue>;
                era: number;
                records: YearlyRecord[];
              }[]
            ).map(renderAllCard)}
      </div>
      {displayList.length === 0 && (
        <div className="no-results">条件に一致する選手が見つかりませんでした。</div>
      )}
    </div>
  );
};

export default BaseballPage;
