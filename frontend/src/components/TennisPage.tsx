/**
 * TennisPage Component
 *
 * This component displays ATP & WTA tennis player data with the following features:
 * - No artificial limits on data display (removed 100-item limit)
 * - Virtual scrolling for optimal performance with large datasets
 * - Filtering by league (ATP/WTA)
 * - Search functionality
 * - Sorting by various statistics
 * - Annual and all-time period views
 *
 * Performance optimizations:
 * - Virtual scrolling renders only visible items
 * - Memoized calculations for filtering and sorting
 * - Efficient data processing with useMemo and useCallback
 */

import React, { useState, useEffect, useMemo, useCallback, useTransition, useRef } from 'react';
import Select from 'react-select';
import { tennisApi } from '../services/api';
import type { TennisPlayerData, Player, YearlyRecord } from '../types';
import './TennisPage.css';

// 集計用関数（メモ化）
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

// 仮想スクロール用の設定
const ITEM_HEIGHT = 400; // 各カードの推定高さ
const WINDOW_SIZE = 10; // 一度にレンダリングするアイテム数

const TennisPage: React.FC = () => {
  const [data, setData] = useState<TennisPlayerData | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [selectedLeague, setSelectedLeague] = useState<string>('all');
  const [searchTerm, setSearchTerm] = useState('');
  const [sortKey, setSortKey] = useState<'name' | 'matches_won' | 'win_percentage'>('name');
  const [sortOrder, setSortOrder] = useState<'asc' | 'desc'>('desc');
  const [periodType, setPeriodType] = useState<'all' | 'annual'>('annual');
  const [expanded, setExpanded] = useState<Record<string, boolean>>({});
  const [isPending, startTransition] = useTransition();
  const [scrollTop, setScrollTop] = useState(0);
  const containerRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    const fetchData = async () => {
      try {
        setLoading(true);
        const tennisData = await tennisApi.getTennisData();
        setData(tennisData);
      } catch (err) {
        setError('データの取得に失敗しました');
        console.error('Error fetching tennis data:', err);
      } finally {
        setLoading(false);
      }
    };
    fetchData();
  }, []);

  // プルダウン用オプション（メモ化）
  const leagueOptions = useMemo(
    () => [
      { value: 'all', label: 'すべて' },
      { value: 'ATP', label: 'ATP' },
      { value: 'WTA', label: 'WTA' },
    ],
    []
  );

  const sortKeyOptions = useMemo(
    () => [
      { value: 'name', label: '名前順' },
      { value: 'matches_won', label: '勝利数順' },
      { value: 'win_percentage', label: '勝率順' },
    ],
    []
  );

  const sortOrderOptions = useMemo(
    () => [
      { value: 'desc', label: '降順' },
      { value: 'asc', label: '昇順' },
    ],
    []
  );

  const periodTypeOptions = useMemo(
    () => [
      { value: 'annual', label: '年度ごと' },
      { value: 'all', label: '全期間合算' },
    ],
    []
  );

  // フィルタリングとソートされたデータをメモ化（遅延処理）
  const displayList = useMemo(() => {
    if (!data) return [];

    let filtered: any[] = [];

    if (periodType === 'annual') {
      // 年度ごと: 各年度ごとにカードを作成
      filtered = data.yearly_records
        .filter((record) => {
          const player = data.players.find((p) => p.id === record.player_id);
          if (!player) return false;
          if (selectedLeague !== 'all' && player.sport?.code !== selectedLeague) return false;
          if (!player.name.toLowerCase().includes(searchTerm.toLowerCase())) return false;
          return true;
        })
        .map((record) => {
          const player = data.players.find((p) => p.id === record.player_id)!;
          return { player, record };
        });
    } else {
      // 全期間: 各選手の全年度合算
      filtered = data.players
        .filter((player) => {
          if (selectedLeague !== 'all' && player.sport?.code !== selectedLeague) return false;
          if (!player.name.toLowerCase().includes(searchTerm.toLowerCase())) return false;
          return true;
        })
        .map((player) => {
          const records = data.yearly_records.filter((r) => r.player_id === player.id);
          const sum = sumStats(records, [
            'matches_won',
            'matches_lost',
            'win_percentage',
            'aces',
            'titles',
          ]);
          return {
            player,
            sum,
            records,
          };
        });
    }

    // ソート
    const sorted = filtered.sort((a, b) => {
      if (sortKey === 'name') {
        return a.player.name.localeCompare(b.player.name) * (sortOrder === 'asc' ? 1 : -1);
      } else {
        const aValue = Number(a.record?.stats?.[sortKey] || a.sum?.[sortKey]) || 0;
        const bValue = Number(b.record?.stats?.[sortKey] || b.sum?.[sortKey]) || 0;
        return (bValue - aValue) * (sortOrder === 'desc' ? 1 : -1);
      }
    });

    // すべてのデータを返す（制限なし）
    return sorted;
  }, [data, selectedLeague, searchTerm, sortKey, sortOrder, periodType]);

  // 仮想スクロール用の表示アイテムを計算
  const visibleItems = useMemo(() => {
    if (!displayList.length) return [];

    const startIndex = Math.floor(scrollTop / ITEM_HEIGHT);
    const endIndex = Math.min(startIndex + WINDOW_SIZE, displayList.length);

    return displayList.slice(startIndex, endIndex).map((item, index) => ({
      ...item,
      index: startIndex + index,
    }));
  }, [displayList, scrollTop]);

  // スクロールハンドラー
  const handleScroll = useCallback((e: React.UIEvent<HTMLDivElement>) => {
    const scrollTop = e.currentTarget.scrollTop;
    setScrollTop(scrollTop);
  }, []);

  // コンテナの高さを計算
  const containerHeight = useMemo(() => {
    return displayList.length * ITEM_HEIGHT;
  }, [displayList.length]);

  const toggleExpand = useCallback((identifier: string) => {
    setExpanded((prev) => ({ ...prev, [identifier]: !prev[identifier] }));
  }, []);

  const getStatLabel = useCallback((stat: string): string => {
    const labels: Record<string, string> = {
      matches_played: '試合数',
      matches_won: '勝利数',
      matches_lost: '敗戦数',
      win_percentage: '勝率',
      sets_won: 'セット勝利数',
      sets_lost: 'セット敗戦数',
      games_won: 'ゲーム勝利数',
      games_lost: 'ゲーム敗戦数',
      aces: 'エース',
      double_faults: 'ダブルフォルト',
      first_serve_percentage: 'ファーストサーブ率',
      first_serve_points_won: 'ファーストサーブポイント獲得数',
      second_serve_points_won: 'セカンドサーブポイント獲得数',
      break_points_converted: 'ブレークポイント獲得数',
      break_points_faced: 'ブレークポイント被獲得数',
      break_point_conversion_rate: 'ブレークポイント獲得率',
      service_games_won: 'サービスゲーム勝利数',
      return_games_won: 'リターンゲーム勝利数',
      tiebreaks_won: 'タイブレーク勝利数',
      tiebreaks_lost: 'タイブレーク敗戦数',
      titles: 'タイトル数',
      finals_reached: '決勝進出数',
      ranking_points: 'ランキングポイント',
      atp_ranking: 'ATPランキング',
      wta_ranking: 'WTAランキング',
    };
    return labels[stat] || stat;
  }, []);

  const renderStats = useCallback(
    (stats: Record<string, number | string | undefined>) => {
      const mainStats = [
        'matches_played',
        'matches_won',
        'matches_lost',
        'win_percentage',
        'aces',
        'double_faults',
        'first_serve_percentage',
        'break_points_converted',
        'titles',
        'ranking_points',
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
    },
    [getStatLabel]
  );

  // 年度ごとモードのカード（メモ化）
  const renderAnnualCard = useCallback(
    (item: { player: Player; record: YearlyRecord }) => {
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
              <span className="value">
                {new Date(player.birth_date).toLocaleDateString('ja-JP')}
              </span>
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
    },
    [renderStats]
  );

  // 全期間モードのカード（メモ化）
  const renderAllCard = useCallback(
    (item: { player: Player; sum: Record<string, number>; records: YearlyRecord[] }) => {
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
              <span className="value">
                {new Date(player.birth_date).toLocaleDateString('ja-JP')}
              </span>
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
    },
    [renderStats, expanded, toggleExpand]
  );

  if (loading) {
    return (
      <div className="loading-container">
        <div className="loading-spinner"></div>
        <div className="loading-text">データを読み込み中...</div>
      </div>
    );
  }

  if (error) {
    return <div className="error">{error}</div>;
  }

  return (
    <div className="tennis-page">
      <div className="page-header">
        <h1>ATP & WTA 選手データベース</h1>
        <p>ATPとWTAの選手データを一覧で確認できます。</p>
      </div>

      <div className="controls">
        <div className="filter-section">
          <label htmlFor="league-filter">リーグ:</label>
          <div style={{ minWidth: 120, zIndex: 10 }}>
            <Select
              inputId="league-filter"
              options={leagueOptions}
              value={leagueOptions.find((opt) => opt.value === selectedLeague)}
              onChange={(opt) => {
                startTransition(() => {
                  setSelectedLeague(opt ? (opt.value as string) : 'all');
                });
              }}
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
            onChange={(e) => {
              startTransition(() => {
                setSearchTerm(e.target.value);
              });
            }}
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
              onChange={(opt) => {
                startTransition(() => {
                  setSortKey(
                    opt ? (opt.value as 'name' | 'matches_won' | 'win_percentage') : 'name'
                  );
                });
              }}
              isSearchable={false}
              styles={{ menu: (base) => ({ ...base, zIndex: 20 }) }}
            />
          </div>
          <div style={{ minWidth: 90, zIndex: 10 }}>
            <Select
              inputId="sort-order"
              options={sortOrderOptions}
              value={sortOrderOptions.find((opt) => opt.value === sortOrder)}
              onChange={(opt) => {
                startTransition(() => {
                  setSortOrder(opt ? (opt.value as 'asc' | 'desc') : 'desc');
                });
              }}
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
              onChange={(opt) => {
                startTransition(() => {
                  setPeriodType(opt ? (opt.value as 'all' | 'annual') : 'annual');
                });
              }}
              isSearchable={false}
              styles={{ menu: (base) => ({ ...base, zIndex: 20 }) }}
            />
          </div>
        </div>
      </div>

      {isPending && (
        <div className="pending-indicator">
          <div className="pending-spinner"></div>
          <span>フィルタリング中...</span>
        </div>
      )}

      <div className="stats-summary">
        <div className="stat-item">
          <span className="stat-label">
            {periodType === 'annual' ? '年度別成績数' : 'ユニーク選手'}
          </span>
          <span className="stat-number">{displayList.length}</span>
        </div>
        {displayList.length > 100 && (
          <div className="stat-item">
            <span className="stat-label">仮想スクロール</span>
            <span className="stat-number">有効</span>
          </div>
        )}
      </div>

      {displayList.length > 1000 && (
        <div className="performance-notice">
          <p>大量のデータを処理中です。仮想スクロールにより最適化されています。</p>
        </div>
      )}

      <div
        className="players-grid"
        ref={containerRef}
        onScroll={handleScroll}
        style={{
          height: '600px',
          overflowY: 'auto',
          position: 'relative',
        }}
      >
        <div style={{ height: containerHeight, position: 'relative' }}>
          {visibleItems.map((item) => {
            const top = item.index * ITEM_HEIGHT;
            return (
              <div
                key={item.index}
                style={{
                  position: 'absolute',
                  top: top,
                  left: 0,
                  right: 0,
                  height: ITEM_HEIGHT,
                }}
              >
                {periodType === 'annual'
                  ? renderAnnualCard(item as { player: Player; record: YearlyRecord })
                  : renderAllCard(
                      item as {
                        player: Player;
                        sum: Record<string, number>;
                        records: YearlyRecord[];
                      }
                    )}
              </div>
            );
          })}
        </div>
      </div>

      {displayList.length === 0 && (
        <div className="no-results">条件に一致する選手が見つかりませんでした。</div>
      )}
    </div>
  );
};

export default TennisPage;
