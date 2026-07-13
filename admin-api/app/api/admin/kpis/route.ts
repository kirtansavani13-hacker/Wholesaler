import { NextResponse } from 'next/server'
import { supabaseAdmin, requireSuperAdmin } from '@/lib/supabase'

export async function GET(req: Request) {
  try {
    await requireSuperAdmin(req)

    // Parallel fetching for performance
    const [runsRes, channelsRes, usersRes] = await Promise.all([
      supabaseAdmin.from('scrape_runs').select('*').order('started_at', { ascending: false }).limit(100),
      supabaseAdmin.from('channels').select('*', { count: 'exact', head: true }).eq('is_active', true),
      supabaseAdmin.from('profiles').select('*', { count: 'exact', head: true }).eq('is_active', true)
    ])

    if (runsRes.error) throw runsRes.error

    const scrapeRuns = runsRes.data
    const totalNewProducts = scrapeRuns.reduce((sum, run) => sum + (run.products_new || 0), 0)
    const totalUpdatedProducts = scrapeRuns.reduce((sum, run) => sum + (run.products_updated || 0), 0)
    
    const kpis = {
      activeChannels: channelsRes.count || 0,
      activeUsers: usersRes.count || 0,
      totalNewProducts,
      totalUpdatedProducts,
      recentRuns: scrapeRuns
    }

    return NextResponse.json({ success: true, kpis })
  } catch (error: any) {
    return NextResponse.json({ error: error.message }, { status: 400 })
  }
}
