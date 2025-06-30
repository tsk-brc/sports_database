import React, { useState, useEffect } from 'react';
import Select from 'react-select';
import { nbaApi } from '../services/api';
import type { NBAPlayerData, Player, YearlyRecord } from '../types';
import './BasketballPage.css';

// 集計用関数
const sumStats = (
  records: { stats: Record<string, number | string | undefined> }[],
  keys: string[]
): Record<string, number> => {
  const result: Record<string, number> = {};
  keys.forEach((key) => {
    result[key] = records.reduce((sum, rec) => sum + (Number(rec.stats[key]) || 0), 0);
  });
  return result;
};

const BasketballPage: React.FC = () => {
  const [data, setData] = useState<NBAPlayerData | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [selectedLeague, setSelectedLeague] = useState<string>('all');
  const [searchTerm, setSearchTerm] = useState('');
  const [sortKey, setSortKey] = useState<'name' | 'points_per_game' | 'rebounds_per_game'>('name');
  const [sortOrder, setSortOrder] = useState<'asc' | 'desc'>('desc');
  const [periodType, setPeriodType] = useState<'all' | 'annual'>('annual');
  const [expanded, setExpanded] = useState<Record<string, boolean>>({});

  useEffect(() => {
    const fetchData = async () => {
      try {
        setLoading(true);
        const basketballData = await nbaApi.getBasketballData();
        setData(basketballData);
      } catch (err) {
        setError('データの取得に失敗しました');
        console.error('Error fetching basketball data:', err);
      } finally {
        setLoading(false);
      }
    };
    fetchData();
  }, []);

  // プルダウン用オプション
  const leagueOptions = [
    { value: 'all', label: 'すべて' },
    { value: 'NBA', label: 'NBA' },
    { value: 'B.LEAGUE', label: 'B.LEAGUE' },
  ];
  const sortKeyOptions = [
    { value: 'name', label: '名前順' },
    { value: 'points_per_game', label: '得点平均順' },
    { value: 'rebounds_per_game', label: 'リバウンド平均順' },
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
    | { player: Player; sum: Record<string, number>; records: YearlyRecord[] }[] = [];
  if (data) {
    if (periodType === 'annual') {
      displayList = data.yearly_records
        .filter((record) => {
          const player = data.players.find((p) => p.id === record.player_id);
          if (!player) return false;
          if (selectedLeague !== 'all' && player.sport?.code !== selectedLeague) return false;
          if (!player.name.toLowerCase().includes(searchTerm.toLowerCase())) return false;
          // フィルタ: 得点平均/リバウンド平均→出場試合1以上
          if (
            (sortKey === 'points_per_game' || sortKey === 'rebounds_per_game') &&
            (!record.games_played || Number(record.games_played) < 1)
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
          const aValue = Number(a.record.stats[sortKey]) || 0;
          const bValue = Number(b.record.stats[sortKey]) || 0;
          return (bValue - aValue) * (sortOrder === 'desc' ? 1 : -1);
        }
      });
    } else {
      // 全期間: 各選手の全年度合算
      displayList = data.players
        .filter((player) => {
          if (selectedLeague !== 'all' && player.sport?.code !== selectedLeague) return false;
          if (!player.name.toLowerCase().includes(searchTerm.toLowerCase())) return false;
          const records = data.yearly_records.filter((r) => r.player_id === player.id);
          const sum = sumStats(records, [
            'points_per_game',
            'rebounds_per_game',
            'assists_per_game',
          ]);
          if (
            (sortKey === 'points_per_game' || sortKey === 'rebounds_per_game') &&
            (!sum[sortKey] || Number(sum[sortKey]) < 1)
          )
            return false;
          return true;
        })
        .map((player) => {
          const records = data.yearly_records.filter((r) => r.player_id === player.id);
          const sum = sumStats(records, [
            'points_per_game',
            'rebounds_per_game',
            'assists_per_game',
          ]);
          return {
            player,
            sum,
            records,
          };
        });
      // ソート
      displayList.sort((a, b) => {
        if (sortKey === 'name') {
          return a.player.name.localeCompare(b.player.name) * (sortOrder === 'asc' ? 1 : -1);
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
      points_per_game: '得点平均',
      rebounds_per_game: 'リバウンド平均',
      assists_per_game: 'アシスト平均',
      steals_per_game: 'スティール平均',
      blocks_per_game: 'ブロック平均',
      field_goal_percentage: 'FG%',
      three_point_percentage: '3P%',
      free_throw_percentage: 'FT%',
      minutes_per_game: '出場時間',
      games_played: '試合数',
    };
    return labels[stat] || stat;
  };

  const renderStats = (stats: Record<string, number | string | undefined>) => {
    const mainStats = [
      'points_per_game',
      'rebounds_per_game',
      'assists_per_game',
      'steals_per_game',
      'blocks_per_game',
      'field_goal_percentage',
      'three_point_percentage',
      'free_throw_percentage',
      'minutes_per_game',
    ];
    return (
      <div className="stats-container">
        <div className="stat-section">
          <div className="stats-grid">
            {mainStats
              .filter((stat) => stats[stat] !== undefined)
              .map((stat) => (
                <div key={stat} className="stat-item">
                  <span className="stat-label">{getStatLabel(stat)}:</span>
                  <span className="stat-value">{stats[stat]}</span>
                </div>
              ))}
          </div>
        </div>
      </div>
    );
  };

  // 年度ごとモードのカード
  const renderAnnualCard = (item: { player: Player; record: YearlyRecord }) => {
    const { player, record } = item;
    const identifier = `${player.player_identifier || player.id}_${record.year}`;
    return (
      <div key={identifier} className="player-card" role="article">
        <div className="player-header">
          <h3 className="player-name">{player.name}</h3>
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
    sum: Record<string, number>;
    records: YearlyRecord[];
  }) => {
    const { player, sum, records } = item;
    const identifier = player.player_identifier || `single_${player.id}`;
    const isExpanded = expanded[identifier];
    return (
      <div key={identifier} className="player-card" role="article">
        <div className="player-header">
          <h3 className="player-name">{player.name}</h3>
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
          {renderStats(sum)}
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
        <h1>NBA & B.LEAGUE 選手データベース</h1>
        <p>NBAとB.LEAGUEの選手データを一覧で確認できます。</p>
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
                setSortKey(
                  opt ? (opt.value as 'name' | 'points_per_game' | 'rebounds_per_game') : 'name'
                )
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
                sum: Record<string, number>;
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

export default BasketballPage;
