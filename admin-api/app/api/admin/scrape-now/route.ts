import { NextResponse } from 'next/server'
import { requireSuperAdmin } from '@/lib/supabase'

export async function POST(req: Request) {
  try {
    await requireSuperAdmin(req)

    const githubPat = process.env.GITHUB_PAT
    const owner = process.env.GITHUB_REPO_OWNER
    const repo = process.env.GITHUB_REPO_NAME

    if (!githubPat || !owner || !repo) {
      throw new Error('GitHub configuration is missing on the server.')
    }

    const response = await fetch(`https://api.github.com/repos/${owner}/${repo}/actions/workflows/scrape.yml/dispatches`, {
      method: 'POST',
      headers: {
        'Accept': 'application/vnd.github.v3+json',
        'Authorization': `token ${githubPat}`,
        'Content-Type': 'application/json'
      },
      body: JSON.stringify({ ref: 'main' }) // assuming default branch is main
    })

    if (!response.ok) {
      const txt = await response.text()
      throw new Error(`GitHub API Error: ${txt}`)
    }

    return NextResponse.json({ success: true, message: 'Scrape triggered successfully' })
  } catch (error: any) {
    return NextResponse.json({ error: error.message }, { status: 400 })
  }
}
