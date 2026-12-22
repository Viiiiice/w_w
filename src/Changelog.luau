return {
	{
		Version = "2.8.2",
		Date = "2026-12-21",
		Changes = {
			"Auto react reads whether the game parried or only blocked. A block from pressing too early moves the marker later",
			"Once an attack has been parried, damage that arrives before it could have landed no longer teaches an earlier marker",
			"Auto parries from a move's own frames are left out of learning"
		}
	}
}
